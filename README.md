# NutriAI

NutriAI is a Flutter mobile app for nutrition, fitness, and AI-assisted meal coaching. It combines daily calorie and macro tracking, workout logs, progress dashboards, water intake, onboarding, and AI-generated nutrition insights in a clean mobile experience.

## Highlights

- Flutter app with Riverpod state management and GoRouter navigation
- Supabase-backed authentication, profiles, meals, workouts, and progress data
- Meal logging through text input, photo analysis flows, and meal enhancement suggestions
- Daily dashboard with calories, macros, water, workout summaries, streaks, and health activity
- Weekly coaching report screens and progress visualizations
- Provider-based AI service layer with OpenAI, Claude, and DeepSeek implementations
- Supabase Edge Functions for meal analysis, insights, and weekly report generation

## Tech Stack

| Area | Tools |
| --- | --- |
| Mobile | Flutter, Dart |
| State and routing | Riverpod, GoRouter |
| Backend services | Supabase, Supabase Edge Functions |
| AI | OpenAI, Claude, DeepSeek service adapters |
| UI and charts | Material, fl_chart, custom theme system |
| Storage and device APIs | flutter_secure_storage, image_picker, health, path_provider |

## Project Structure

```text
lib/
  core/             App config, routing, theme, shared widgets
  data/             Remote data sources, models, repository implementations
  domain/           Entities and repository contracts
  presentation/     Feature screens, providers, and widgets
  services/         AI, health, and local storage services
supabase/
  functions/        Edge functions for AI workflows
  migrations/       Database schema
assets/             Fonts, images, icons, and animations
```

## Run Locally

1. Install Flutter and enable your target platform.
2. Copy `.env.example` to `.env` and add Supabase / AI provider values if you want live integrations.
3. Install dependencies:

```bash
flutter pub get
```

4. Start the app:

```bash
flutter run
```

The app can run in demo mode when Supabase values are not configured.

## Portfolio Notes

This repository is suitable as a portfolio project because it shows a layered Flutter architecture, real feature modules, AI integration boundaries, and backend-aware mobile workflows. Screenshots should be added under a future `docs/screenshots/` folder before publishing the final portfolio page.
