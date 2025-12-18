# Database Schema Refactoring Guide

## Overview

The database has been changed from storing individual challenge records to storing all challenges for a day in a single JSON array within one row per user per day.

## Required Changes

### 1. Models Updated ✅

- `UserDailyChallenge` - Now contains a list of `ChallengeProgress`
- `ChallengeProgress` - New model for individual challenge progress within a day

### 2. State Updates ✅

- `UserProgressLoaded.userDailyChallenges` → `UserProgressLoaded.todayUserChallenges` (single object, nullable)

### 3. Service Updates Needed

#### user_progress_service.dart

Change:

```dart
Future<List<UserDailyChallenge>> fetchUserDailyChallengesProgress(String userId)
```

To:

```dart
Future<UserDailyChallenge?> fetchTodayUserChallenges(String userId) async {
  final today = DateTime.now().toIso8601String().split('T')[0];

  final result = await supabase
      .from('user_daily_challenges')
      .select('*, daily_challenges!inner(*)')
      .eq('user_id', userId)
      .eq('date', today)
      .maybeSingle();

  if (result == null) {
    return null; // No challenges for today yet
  }

  // Fetch all daily challenges to map them
  final allChallenges = await fetchDailyChallenges();

  return UserDailyChallenge.fromJson(result, allChallenges);
}
```

Also add method to create today's challenges:

```dart
Future<UserDailyChallenge> createTodayUserChallenges(
  String userId,
  List<DailyChallengeModel> todayChallenges,
) async {
  final today = DateTime.now().toIso8601String().split('T')[0];

  final challengesJson = todayChallenges.map((c) => {
    'challenge_id': c.id,
    'completed': 0,
  }).toList();

  final result = await supabase
      .from('user_daily_challenges')
      .insert({
        'user_id': userId,
        'date': today,
        'challenges': challengesJson,
      })
      .select()
      .single();

  return UserDailyChallenge.fromJson(result, todayChallenges);
}
```

Update challenge progress:

```dart
Future<void> updateChallengeProgress(
  String userDailyChallengeId,
  int challengeId,
  int newCompleted,
) async {
  // Get current challenges array
  final current = await supabase
      .from('user_daily_challenges')
      .select('challenges')
      .eq('id', userDailyChallengeId)
      .single();

  final challenges = List<Map<String, dynamic>>.from(current['challenges']);

  // Update the specific challenge
  for (var i = 0; i < challenges.length; i++) {
    if (challenges[i]['challenge_id'] == challengeId) {
      challenges[i]['completed'] = newCompleted;
      break;
    }
  }

  // Save back
  await supabase
      .from('user_daily_challenges')
      .update({
        'challenges': challenges,
        'updated_at': DateTime.now().toIso8601String(),
      })
      .eq('id', userDailyChallengeId);
}
```

### 4. Controller Updates

Update `user_data_controller.dart` to match new service signatures.

### 5. Cubit Updates

Update `user_progress_cubit.dart`:

- Change `loadUserProgress()` to fetch single `UserDailyChallenge`
- Create challenges if they don't exist for today
- Update all emit statements to use `todayUserChallenges`

### 6. Widget Updates

All widgets using `userDailyChallenges` need to change to `todayUserChallenges?.challenges ?? []`

### 7. Automatic Daily Challenge Creation

#### Option 1: Edge Function (Recommended)

Create a Supabase Edge Function that runs daily:

```typescript
// supabase/functions/create-daily-challenges/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
  );

  const today = new Date().toISOString().split("T")[0];

  // Get all users
  const { data: users } = await supabase.from("users").select("id");

  // Get today's 3 random challenges
  const { data: allChallenges } = await supabase
    .from("daily_challenges")
    .select("*");

  // Use deterministic shuffle based on date
  // ... shuffle logic ...
  const todayChallenges = shuffled.slice(0, 3);

  // Create challenges for all users who don't have them yet
  for (const user of users) {
    const { data: existing } = await supabase
      .from("user_daily_challenges")
      .select("id")
      .eq("user_id", user.id)
      .eq("date", today)
      .maybeSingle();

    if (!existing) {
      await supabase.from("user_daily_challenges").insert({
        user_id: user.id,
        date: today,
        challenges: todayChallenges.map((c) => ({
          challenge_id: c.id,
          completed: 0,
        })),
      });
    }
  }

  return new Response(JSON.stringify({ success: true }), {
    headers: { "Content-Type": "application/json" },
  });
});
```

Schedule with cron:

```bash
supabase functions deploy create-daily-challenges
# Then in Supabase dashboard, set up cron to call this at midnight
```

#### Option 2: Database Function + Trigger

Create a database function that runs when user logs in:

```sql
CREATE OR REPLACE FUNCTION ensure_today_challenges()
RETURNS TRIGGER AS $$
DECLARE
  today_date DATE := CURRENT_DATE;
  challenge_exists BOOLEAN;
BEGIN
  -- Check if user has challenges for today
  SELECT EXISTS (
    SELECT 1
    FROM user_daily_challenges
    WHERE user_id = NEW.user_id
    AND date = today_date
  ) INTO challenge_exists;

  -- If not, create them
  IF NOT challenge_exists THEN
    -- Get today's 3 challenges (deterministic based on date)
    INSERT INTO user_daily_challenges (user_id, date, challenges)
    SELECT
      NEW.user_id,
      today_date,
      jsonb_agg(jsonb_build_object('challenge_id', id, 'completed', 0))
    FROM (
      SELECT id
      FROM daily_challenges
      ORDER BY md5(id::text || today_date::text)
      LIMIT 3
    ) daily_chall;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger on user_progress updates (when user opens app)
CREATE TRIGGER ensure_daily_challenges_trigger
AFTER UPDATE ON user_progress
FOR EACH ROW
EXECUTE FUNCTION ensure_today_challenges();
```

#### Option 3: Client-side (Simplest for now)

In the cubit's `loadUserProgress()`, check if today's challenges exist, and create them if not.

## Migration Steps

1. Deploy new database schema ✅
2. Update models ✅
3. Update state ✅
4. Update service methods
5. Update controller
6. Update cubit
7. Update all UI widgets
8. Test thoroughly
9. Deploy automatic challenge creation

## Files to Update

- [x] `/lib/features/user_data/models/user_daily_challenge.dart`
- [x] `/lib/features/home/presentation/cubit/user_progress_state.dart`
- [ ] `/lib/features/user_data/services/user_progress_service.dart`
- [ ] `/lib/features/user_data/services/user_progress_service_abstract.dart`
- [ ] `/lib/features/user_data/controller/user_data_controller.dart`
- [ ] `/lib/features/user_data/controller/user_controller_abstract.dart`
- [ ] `/lib/features/home/presentation/cubit/user_progress_cubit.dart`
- [ ] `/lib/features/home/presentation/screens/home_screen.dart`
- [ ] `/lib/features/home/presentation/screens/today_challenges/today_challenges.dart`
- [ ] `/lib/features/home/presentation/widgets/today_challenges_list_view.dart`
- [ ] `/lib/features/home/presentation/screens/today_challenges/widgets/challenge_card.dart`
- [ ] All other widgets using challenges
