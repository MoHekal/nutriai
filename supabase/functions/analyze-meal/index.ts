import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface AnalyzeMealRequest {
  meal_id: string;
  user_id: string;
  photo_url?: string;
  raw_input_text?: string;
  source_type: 'photo' | 'text';
  meal_type: string;
}

interface ParsedFoodItem {
  name: string;
  quantity: number;
  unit: string;
  calories: number;
  protein_g: number;
  carbs_g: number;
  fat_g: number;
  fiber_g: number;
  confidence: number;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
    );

    const { meal_id, user_id, photo_url, raw_input_text, source_type, meal_type } =
      (await req.json()) as AnalyzeMealRequest;

    // Get user context for better AI analysis
    const { data: user } = await supabase
      .from('users')
      .select('diet_type, allergies, goal_type')
      .eq('id', user_id)
      .single();

    const { data: goal } = await supabase
      .from('goals')
      .select('daily_calorie_target, daily_protein_target')
      .eq('user_id', user_id)
      .eq('is_active', true)
      .single();

    // Build AI prompt
    const systemPrompt = `You are a nutrition analysis AI for a European fitness app.
Given a food ${source_type === 'photo' ? 'photo' : 'description'}, identify each food item with estimated quantities and nutritional values.

User context:
- Diet type: ${user?.diet_type ?? 'standard'}
- Allergies: ${user?.allergies?.join(', ') || 'none'}
- Goal: ${user?.goal_type ?? 'general_health'}
- Daily calorie target: ${goal?.daily_calorie_target ?? 2000} kcal

Respond ONLY in JSON format:
{
  "items": [
    {
      "name": "string",
      "quantity": number,
      "unit": "g|ml|serving|piece|slice|cup|tbsp|tsp",
      "calories": number,
      "protein_g": number,
      "carbs_g": number,
      "fat_g": number,
      "fiber_g": number,
      "confidence": number (0.0-1.0)
    }
  ],
  "meal_description": "brief description of the meal",
  "overall_confidence": number (0.0-1.0)
}

Rules:
- Consider European food items and portion sizes
- Be conservative with calorie estimates
- Flag low-confidence items (confidence < 0.7)
- Include fiber estimates
- Use metric units (g, ml) when possible`;

    let userMessage: string;
    let imageBase64: string | null = null;

    if (source_type === 'photo' && photo_url) {
      // Download image from Supabase Storage
      const { data: imageData } = await supabase.storage
        .from('meal-photos')
        .download(photo_url);

      if (imageData) {
        const arrayBuffer = await imageData.arrayBuffer();
        imageBase64 = btoa(String.fromCharCode(...new Uint8Array(arrayBuffer)));
      }
      userMessage = 'Analyze the food items in this photo. Identify each item, estimate portions, and provide nutritional breakdown.';
    } else {
      userMessage = `Analyze this meal: ${raw_input_text}`;
    }

    // Call AI provider (DeepSeek R1 by default, falls back to Claude for images)
    const aiProvider = Deno.env.get('AI_PROVIDER') ?? 'deepseek';
    const deepseekApiKey = Deno.env.get('DEEPSEEK_API_KEY');
    const claudeApiKey = Deno.env.get('CLAUDE_API_KEY');
    const deepseekBaseUrl = Deno.env.get('DEEPSEEK_BASE_URL') ?? 'http://localhost:11434';

    let aiText = '';

    if (aiProvider === 'deepseek' || (!claudeApiKey && deepseekApiKey)) {
      // DeepSeek R1 — text-only model, works for text meal descriptions
      // For photos: user must provide a text description alongside the photo
      const fullPrompt = `${systemPrompt}\n\n---\n\n${userMessage}${
        imageBase64 ? '\n\nNote: A meal photo was provided. Please analyze based on the text description.' : ''
      }`;

      const dsResponse = await fetch(`${deepseekBaseUrl}/v1/chat/completions`, {
        method: 'POST',
        headers: {
          ...(deepseekApiKey ? { 'Authorization': `Bearer ${deepseekApiKey}` } : {}),
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: Deno.env.get('DEEPSEEK_MODEL') ?? 'deepseek-r1:14b',
          max_tokens: 2048,
          messages: [{ role: 'user', content: fullPrompt }],
        }),
      });

      const dsResult = await dsResponse.json();
      aiText = dsResult.choices?.[0]?.message?.content ?? '';
    } else {
      // Claude — supports both text and vision (image analysis)
      const messages: any[] = [];

      if (imageBase64) {
        messages.push({
          role: 'user',
          content: [
            {
              type: 'image',
              source: {
                type: 'base64',
                media_type: 'image/jpeg',
                data: imageBase64,
              },
            },
            { type: 'text', text: userMessage },
          ],
        });
      } else {
        messages.push({ role: 'user', content: userMessage });
      }

      const claudeResponse = await fetch('https://api.anthropic.com/v1/messages', {
        method: 'POST',
        headers: {
          'x-api-key': claudeApiKey!,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
        },
        body: JSON.stringify({
          model: 'claude-sonnet-4-20250514',
          max_tokens: 2048,
          system: systemPrompt,
          messages,
        }),
      });

      const claudeResult = await claudeResponse.json();
      aiText = claudeResult.content?.[0]?.text ?? '';
    }

    // Parse AI response
    let parsed: { items: ParsedFoodItem[]; meal_description?: string; overall_confidence?: number };
    try {
      parsed = JSON.parse(aiText);
    } catch {
      // Try to extract JSON from response
      const jsonMatch = aiText.match(/\{[\s\S]*\}/);
      parsed = jsonMatch ? JSON.parse(jsonMatch[0]) : { items: [] };
    }

    // Insert meal items
    const mealItems = parsed.items.map((item: ParsedFoodItem) => ({
      meal_id,
      user_id,
      food_name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      calories: item.calories,
      protein: item.protein_g,
      carbs: item.carbs_g,
      fat: item.fat_g,
      fiber: item.fiber_g,
      sugar: 0,
    }));

    if (mealItems.length > 0) {
      await supabase.from('meal_items').insert(mealItems);
    }

    // Update meal with confidence and AI response
    const totalCalories = parsed.items.reduce((sum: number, i: ParsedFoodItem) => sum + i.calories, 0);
    const totalProtein = parsed.items.reduce((sum: number, i: ParsedFoodItem) => sum + i.protein_g, 0);
    const totalCarbs = parsed.items.reduce((sum: number, i: ParsedFoodItem) => sum + i.carbs_g, 0);
    const totalFat = parsed.items.reduce((sum: number, i: ParsedFoodItem) => sum + i.fat_g, 0);

    await supabase
      .from('meals')
      .update({
        confidence_score: parsed.overall_confidence ?? 0.8,
        ai_raw_response: aiResult,
        total_calories: totalCalories,
        total_protein: totalProtein,
        total_carbs: totalCarbs,
        total_fat: totalFat,
        notes: parsed.meal_description,
      })
      .eq('id', meal_id);

    return new Response(
      JSON.stringify({
        success: true,
        meal_id,
        items: parsed.items,
        total_calories: totalCalories,
        total_protein: totalProtein,
        total_carbs: totalCarbs,
        total_fat: totalFat,
        confidence: parsed.overall_confidence,
        description: parsed.meal_description,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ success: false, error: (error as Error).message }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 500,
      },
    );
  }
});
