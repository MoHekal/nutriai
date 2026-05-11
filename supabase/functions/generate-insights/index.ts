import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
    );

    const body = await req.json().catch(() => ({}));
    const specificUserId = body.user_id as string | undefined;
    const today = new Date().toISOString().split('T')[0];

    // Get users
    let usersQuery = supabase
      .from('users')
      .select('id, full_name, goal_type, diet_type, allergies')
      .eq('onboarding_completed', true);

    if (specificUserId) {
      usersQuery = usersQuery.eq('id', specificUserId);
    }

    const { data: users } = await usersQuery.limit(50);
    const results: any[] = [];

    for (const user of users ?? []) {
      try {
        // Check daily insight limit (max 3 per day)
        const { count: todayInsights } = await supabase
          .from('ai_insights')
          .select('id', { count: 'exact', head: true })
          .eq('user_id', user.id)
          .gte('created_at', `${today}T00:00:00`)
          .lte('created_at', `${today}T23:59:59`);

        if ((todayInsights ?? 0) >= 3) {
          results.push({ user_id: user.id, skipped: true, reason: 'daily limit reached' });
          continue;
        }

        // Fetch recent data (last 3 days)
        const threeDaysAgo = new Date();
        threeDaysAgo.setDate(threeDaysAgo.getDate() - 3);
        const threeDaysAgoStr = threeDaysAgo.toISOString().split('T')[0];

        const [summariesRes, goalsRes, workoutsRes] = await Promise.all([
          supabase
            .from('daily_summaries')
            .select('*')
            .eq('user_id', user.id)
            .gte('summary_date', threeDaysAgoStr)
            .order('summary_date', { ascending: false }),
          supabase
            .from('goals')
            .select('*')
            .eq('user_id', user.id)
            .eq('is_active', true)
            .single(),
          supabase
            .from('workouts')
            .select('*')
            .eq('user_id', user.id)
            .gte('started_at', `${threeDaysAgoStr}T00:00:00`)
            .order('started_at', { ascending: false }),
        ]);

        const summaries = summariesRes.data ?? [];
        const goal = goalsRes.data;
        const workouts = workoutsRes.data ?? [];

        if (summaries.length === 0) {
          results.push({ user_id: user.id, skipped: true, reason: 'no recent data' });
          continue;
        }

        // Compute patterns
        const calorieTarget = goal?.daily_calorie_target ?? 2000;
        const proteinTarget = goal?.daily_protein_target ?? 120;

        const dataContext = `
User: ${user.full_name || 'User'}, Goal: ${user.goal_type}
Diet: ${user.diet_type}, Allergies: ${user.allergies?.join(', ') || 'none'}
Targets: ${calorieTarget} kcal, ${proteinTarget}g protein

Last ${summaries.length} days:
${summaries
  .map(
    (d: any) =>
      `  ${d.summary_date}: ${d.total_calories?.toFixed(0) ?? '?'} kcal (target: ${calorieTarget}), ${d.total_protein?.toFixed(0) ?? '?'}g protein (target: ${proteinTarget}g), ${d.meals_logged ?? 0} meals, ${d.total_workout_minutes ?? 0} min exercise`,
  )
  .join('\n')}

Recent workouts: ${workouts.length > 0 ? workouts.map((w: any) => `${w.workout_type} (${w.duration_min}min)`).join(', ') : 'none'}`;

        const systemPrompt = `You are a concise nutrition and fitness insight generator.
Analyze the user's recent data and generate 1-2 actionable insights.

Respond in JSON format:
{
  "insights": [
    {
      "type": "nutrition_tip|workout_suggestion|goal_alert|pattern|warning|achievement",
      "title": "short title (max 50 chars)",
      "message": "1-2 sentence insight with specific numbers",
      "priority": 1-5 (1=highest)
    }
  ]
}

Rules:
- Only generate insights if there's something meaningful to say
- Reference specific numbers from the data
- Keep messages actionable and encouraging
- Priority 1-2: urgent (calorie overshoot >30%, zero protein days, injury risk)
- Priority 3: notable patterns worth mentioning
- Priority 4-5: positive reinforcement, streaks, nice-to-know
- Don't repeat the same type of insight within 24h
- Max 2 insights per analysis`;

        const aiResponse = await fetch('https://api.anthropic.com/v1/messages', {
          method: 'POST',
          headers: {
            'x-api-key': Deno.env.get('CLAUDE_API_KEY')!,
            'anthropic-version': '2023-06-01',
            'content-type': 'application/json',
          },
          body: JSON.stringify({
            model: 'claude-sonnet-4-20250514',
            max_tokens: 1024,
            system: systemPrompt,
            messages: [{ role: 'user', content: dataContext }],
          }),
        });

        const aiResult = await aiResponse.json();
        const aiText = aiResult.content?.[0]?.text ?? '';

        let parsed: { insights: any[] };
        try {
          parsed = JSON.parse(aiText);
        } catch {
          const jsonMatch = aiText.match(/\{[\s\S]*\}/);
          parsed = jsonMatch ? JSON.parse(jsonMatch[0]) : { insights: [] };
        }

        // Insert insights
        const insightRows = (parsed.insights ?? []).map((insight: any) => ({
          user_id: user.id,
          insight_type: insight.type || 'nutrition_tip',
          title: insight.title,
          message: insight.message,
          priority: insight.priority ?? 3,
          related_date: today,
          status: 'unread',
        }));

        if (insightRows.length > 0) {
          await supabase.from('ai_insights').insert(insightRows);
        }

        results.push({
          user_id: user.id,
          success: true,
          insights_generated: insightRows.length,
        });
      } catch (userError) {
        results.push({
          user_id: user.id,
          success: false,
          error: (userError as Error).message,
        });
      }
    }

    return new Response(
      JSON.stringify({ success: true, processed: results.length, results }),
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
