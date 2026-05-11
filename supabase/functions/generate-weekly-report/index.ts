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

    // Calculate week boundaries (Monday to Sunday)
    const now = new Date();
    const dayOfWeek = now.getDay();
    const mondayOffset = dayOfWeek === 0 ? 6 : dayOfWeek - 1;
    const weekEnd = new Date(now);
    weekEnd.setDate(now.getDate() - mondayOffset - 1); // Last Sunday
    const weekStart = new Date(weekEnd);
    weekStart.setDate(weekEnd.getDate() - 6); // Previous Monday

    const weekStartStr = weekStart.toISOString().split('T')[0];
    const weekEndStr = weekEnd.toISOString().split('T')[0];

    // Get users to process
    let usersQuery = supabase
      .from('users')
      .select('id, full_name, goal_type')
      .eq('onboarding_completed', true);

    if (specificUserId) {
      usersQuery = usersQuery.eq('id', specificUserId);
    }

    const { data: users } = await usersQuery.limit(50);

    const results: any[] = [];

    for (const user of users ?? []) {
      try {
        // Fetch week's data
        const [summariesRes, goalsRes, mealsRes, workoutsRes, metricsRes] =
          await Promise.all([
            supabase
              .from('daily_summaries')
              .select('*')
              .eq('user_id', user.id)
              .gte('summary_date', weekStartStr)
              .lte('summary_date', weekEndStr)
              .order('summary_date'),
            supabase
              .from('goals')
              .select('*')
              .eq('user_id', user.id)
              .eq('is_active', true)
              .single(),
            supabase
              .from('meals')
              .select('*, meal_items(*)')
              .eq('user_id', user.id)
              .gte('logged_at', `${weekStartStr}T00:00:00`)
              .lte('logged_at', `${weekEndStr}T23:59:59`),
            supabase
              .from('workouts')
              .select('*')
              .eq('user_id', user.id)
              .gte('started_at', `${weekStartStr}T00:00:00`)
              .lte('started_at', `${weekEndStr}T23:59:59`),
            supabase
              .from('body_metrics')
              .select('*')
              .eq('user_id', user.id)
              .gte('recorded_at', weekStartStr)
              .lte('recorded_at', weekEndStr)
              .order('recorded_at'),
          ]);

        const summaries = summariesRes.data ?? [];
        const goal = goalsRes.data;
        const meals = mealsRes.data ?? [];
        const workouts = workoutsRes.data ?? [];
        const metrics = metricsRes.data ?? [];

        // Compute aggregates
        const totalCalories = summaries.reduce(
          (s: number, d: any) => s + (d.total_calories ?? 0), 0);
        const totalProtein = summaries.reduce(
          (s: number, d: any) => s + (d.total_protein ?? 0), 0);
        const avgCalories = summaries.length > 0 ? totalCalories / summaries.length : 0;
        const avgProtein = summaries.length > 0 ? totalProtein / summaries.length : 0;

        const calorieTarget = goal?.daily_calorie_target ?? 2000;
        const proteinTarget = goal?.daily_protein_target ?? 120;

        const daysOnCalorieTarget = summaries.filter(
          (d: any) =>
            Math.abs((d.total_calories ?? 0) - calorieTarget) / calorieTarget < 0.15,
        ).length;

        const daysOnProteinTarget = summaries.filter(
          (d: any) => (d.total_protein ?? 0) >= proteinTarget * 0.85,
        ).length;

        const totalWorkouts = workouts.length;
        const totalWorkoutMin = workouts.reduce(
          (s: number, w: any) => s + (w.duration_min ?? 0), 0);

        const weightStart = metrics.length > 0 ? metrics[0].weight_kg : null;
        const weightEnd =
          metrics.length > 0 ? metrics[metrics.length - 1].weight_kg : null;
        const weightChange =
          weightStart && weightEnd ? weightEnd - weightStart : null;

        // Build AI prompt
        const dataContext = `
Weekly Summary for ${user.full_name || 'User'}:
- Week: ${weekStartStr} to ${weekEndStr}
- Goal: ${user.goal_type}
- Daily calorie target: ${calorieTarget} kcal
- Daily protein target: ${proteinTarget}g

Nutrition:
- Average daily calories: ${avgCalories.toFixed(0)} kcal
- Average daily protein: ${avgProtein.toFixed(0)}g
- Days within calorie target (±15%): ${daysOnCalorieTarget}/7
- Days hitting protein target (≥85%): ${daysOnProteinTarget}/7
- Total meals logged: ${meals.length}

Activity:
- Total workouts: ${totalWorkouts}
- Total workout minutes: ${totalWorkoutMin}
- Workout target: ${goal?.weekly_workout_target ?? 3}/week

Body:
${weightChange !== null ? `- Weight change: ${weightChange > 0 ? '+' : ''}${weightChange.toFixed(1)} kg` : '- No weight data logged'}

Daily breakdown:
${summaries
  .map(
    (d: any) =>
      `  ${d.summary_date}: ${d.total_calories?.toFixed(0) ?? '?'} kcal, ${d.total_protein?.toFixed(0) ?? '?'}g protein, ${d.total_workout_minutes ?? 0} min exercise`,
  )
  .join('\n')}`;

        const systemPrompt = `You are a friendly, supportive fitness and nutrition coach writing a weekly report.
Generate a personalized weekly report based on the user's data.

Respond in JSON format:
{
  "narrative": "A 3-4 paragraph coaching summary in a warm, encouraging tone. Highlight wins first, then areas for improvement, then actionable advice.",
  "adherence_score": number (0-100, based on how closely they followed their targets),
  "highlights": ["positive observation 1", "positive observation 2", ...],
  "improvements": ["area for improvement 1", "area for improvement 2", ...],
  "focus_suggestions": ["specific actionable tip 1", "specific actionable tip 2", "specific actionable tip 3"],
  "main_focus": "single most important focus area for next week"
}

Rules:
- Be encouraging but honest
- Make suggestions specific and actionable
- Reference actual numbers from their data
- Keep highlights to 2-4 items, improvements to 2-3
- Focus suggestions should be concrete actions, not generic advice`;

        const aiResponse = await fetch('https://api.anthropic.com/v1/messages', {
          method: 'POST',
          headers: {
            'x-api-key': Deno.env.get('CLAUDE_API_KEY')!,
            'anthropic-version': '2023-06-01',
            'content-type': 'application/json',
          },
          body: JSON.stringify({
            model: 'claude-sonnet-4-20250514',
            max_tokens: 2048,
            system: systemPrompt,
            messages: [{ role: 'user', content: dataContext }],
          }),
        });

        const aiResult = await aiResponse.json();
        const aiText = aiResult.content?.[0]?.text ?? '';

        let report: any;
        try {
          report = JSON.parse(aiText);
        } catch {
          const jsonMatch = aiText.match(/\{[\s\S]*\}/);
          report = jsonMatch
            ? JSON.parse(jsonMatch[0])
            : {
                narrative: 'Unable to generate report this week.',
                adherence_score: 0,
                highlights: [],
                improvements: [],
                focus_suggestions: [],
                main_focus: 'Log your meals consistently',
              };
        }

        // Save report
        await supabase.from('weekly_reports').upsert(
          {
            user_id: user.id,
            week_start: weekStartStr,
            week_end: weekEndStr,
            report_json: {
              avg_calories: avgCalories,
              avg_protein: avgProtein,
              days_on_calorie_target: daysOnCalorieTarget,
              days_on_protein_target: daysOnProteinTarget,
              total_workouts: totalWorkouts,
              total_workout_min: totalWorkoutMin,
              weight_change: weightChange,
            },
            report_text: report.narrative,
            adherence_score: report.adherence_score,
            main_focus: report.main_focus,
            highlights: report.highlights,
            improvements: report.improvements,
          },
          { onConflict: 'user_id,week_start' },
        );

        // Create notification insight
        await supabase.from('ai_insights').insert({
          user_id: user.id,
          insight_type: 'weekly_summary',
          title: 'Your weekly report is ready',
          message: `Week of ${weekStartStr}: Adherence score ${report.adherence_score}%. ${report.main_focus}`,
          priority: 2,
          related_date: weekEndStr,
          status: 'unread',
        });

        results.push({ user_id: user.id, success: true });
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
