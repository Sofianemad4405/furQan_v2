-- ======================================================================
-- UPDATED RPC FUNCTIONS FOR FURQAN APP
-- ======================================================================

-- ======================================================================
-- apply_user_activity - Main activity tracking function
-- Updates BOTH user_progress and user_daily_progress tables
-- ======================================================================

DROP FUNCTION IF EXISTS apply_user_activity(TEXT, JSONB);

CREATE OR REPLACE FUNCTION public.apply_user_activity(
  activity_type text,
  payload jsonb
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  uid uuid := auth.uid();
  today date := current_date;

  hassanat_inc integer := 0;
  reading_time_inc double precision := 0;
  listening_time_inc double precision := 0;

  surah_id int;
  ayah_id int;
  letters_count int;
  count_inc int;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  -- ==============================
  -- ENSURE ROWS EXIST IN BOTH TABLES
  -- ==============================
  
  -- Ensure daily progress row exists for today
  INSERT INTO user_daily_progress (user_id, day)
  VALUES (uid, today)
  ON CONFLICT (user_id, day) DO NOTHING;

  -- Ensure total progress row exists
  INSERT INTO user_progress (user_id)
  VALUES (uid)
  ON CONFLICT (user_id) DO NOTHING;

  -- ======================
  -- READ AYAH
  -- Updates: total_hassanat, ayahs_read (jsonb)
  -- ======================
  IF activity_type = 'read_ayah' THEN
    surah_id := (payload->>'surah_id')::int;
    ayah_id := (payload->>'ayah_id')::int;
    letters_count := (payload->>'letters_count')::int;

    -- Calculate hassanat: each letter = 10 hassanat
    hassanat_inc := letters_count * 10;

    -- Update DAILY progress
    UPDATE user_daily_progress
    SET 
      total_hassanat = total_hassanat + hassanat_inc,
      ayahs_read = ayahs_read || jsonb_build_object(
        surah_id::text,
        COALESCE(ayahs_read->(surah_id::text), '[]'::jsonb) || jsonb_build_array(ayah_id)
      ),
      updated_at = now()
    WHERE user_id = uid AND day = today;

    -- Update TOTAL progress
    UPDATE user_progress
    SET 
      total_hassanat = total_hassanat + hassanat_inc,
      ayahs_read = ayahs_read || jsonb_build_object(
        surah_id::text,
        COALESCE(ayahs_read->(surah_id::text), '[]'::jsonb) || jsonb_build_array(ayah_id)
      ),
      updated_at = now()
    WHERE user_id = uid;

  -- ======================
  -- FINISH SURAH
  -- Updates: surahs_read_ids (array)
  -- ======================
  ELSIF activity_type = 'finish_surah' THEN
    surah_id := (payload->>'surah_id')::int;

    -- Update DAILY progress
    UPDATE user_daily_progress
    SET 
      surahs_read_ids = array_append(surahs_read_ids, surah_id),
      updated_at = now()
    WHERE user_id = uid AND day = today;

    -- Update TOTAL progress
    UPDATE user_progress
    SET 
      surahs_read_ids = array_append(surahs_read_ids, surah_id),
      updated_at = now()
    WHERE user_id = uid;

  -- ======================
  -- ZIKR (Azkar)
  -- Updates: azkar_recited
  -- ======================
  ELSIF activity_type = 'zikr' THEN
    count_inc := (payload->>'count')::int;

    -- Update DAILY progress
    UPDATE user_daily_progress
    SET 
      azkar_recited = azkar_recited + count_inc,
      updated_at = now()
    WHERE user_id = uid AND day = today;

    -- Update TOTAL progress
    UPDATE user_progress
    SET 
      azkar_recited = azkar_recited + count_inc,
      updated_at = now()
    WHERE user_id = uid;

  -- ======================
  -- DUA
  -- Updates: duas_recited
  -- ======================
  ELSIF activity_type = 'dua' THEN
    count_inc := (payload->>'count')::int;

    -- Update DAILY progress
    UPDATE user_daily_progress
    SET 
      duas_recited = duas_recited + count_inc,
      updated_at = now()
    WHERE user_id = uid AND day = today;

    -- Update TOTAL progress
    UPDATE user_progress
    SET 
      duas_recited = duas_recited + count_inc,
      updated_at = now()
    WHERE user_id = uid;

  -- ======================
  -- READING TIME
  -- Updates: reading_time (minutes)
  -- ======================
  ELSIF activity_type = 'reading_time' THEN
    reading_time_inc := (payload->>'minutes')::double precision;

    -- Update DAILY progress
    UPDATE user_daily_progress
    SET 
      reading_time = reading_time + reading_time_inc,
      updated_at = now()
    WHERE user_id = uid AND day = today;

    -- Update TOTAL progress
    UPDATE user_progress
    SET 
      reading_time = reading_time + reading_time_inc,
      updated_at = now()
    WHERE user_id = uid;

  -- ======================
  -- LISTENING TIME
  -- Updates: listening_minutes, surahs_listened_ids
  -- ======================
  ELSIF activity_type = 'listening_time' THEN
    listening_time_inc := (payload->>'minutes')::double precision;
    surah_id := (payload->>'surah_id')::int;

    -- Update DAILY progress
    UPDATE user_daily_progress
    SET 
      listening_minutes = listening_minutes + listening_time_inc,
      surahs_listened_ids = array_append(surahs_listened_ids, surah_id),
      updated_at = now()
    WHERE user_id = uid AND day = today;

    -- Update TOTAL progress
    UPDATE user_progress
    SET 
      listening_minutes = listening_minutes + listening_time_inc,
      surahs_listened_ids = array_append(surahs_listened_ids, surah_id),
      updated_at = now()
    WHERE user_id = uid;

  ELSE
    RAISE EXCEPTION 'Unknown activity type: %', activity_type;
  END IF;
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION apply_user_activity(TEXT, JSONB) TO authenticated;

-- ======================================================================
-- get_today_stats RPC Function
-- Returns today's daily progress
-- ======================================================================

DROP FUNCTION IF EXISTS get_today_stats();

CREATE OR REPLACE FUNCTION get_today_stats()
RETURNS TABLE (
  total_hassanat INTEGER,
  daily_challenges_completed INTEGER,
  completed_challenges_ids INTEGER[],
  ayahs_read JSONB,
  surahs_read_ids INTEGER[],
  surahs_listened_ids INTEGER[],
  azkar_recited INTEGER,
  duas_recited INTEGER,
  reading_time DOUBLE PRECISION,
  listening_minutes DOUBLE PRECISION
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_today DATE := CURRENT_DATE;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'User not authenticated';
  END IF;

  -- Ensure row exists for today
  INSERT INTO user_daily_progress (user_id, day)
  VALUES (v_user_id, v_today)
  ON CONFLICT (user_id, day) DO NOTHING;

  RETURN QUERY
  SELECT 
    udp.total_hassanat,
    udp.daily_challenges_completed,
    udp.completed_challenges_ids,
    udp.ayahs_read,
    udp.surahs_read_ids,
    udp.surahs_listened_ids,
    udp.azkar_recited,
    udp.duas_recited,
    udp.reading_time,
    udp.listening_minutes
  FROM user_daily_progress udp
  WHERE udp.user_id = v_user_id AND udp.day = v_today;
END;
$$;

GRANT EXECUTE ON FUNCTION get_today_stats() TO authenticated;

-- ======================================================================
-- get_monthly_stats RPC Function (reads from user_progress)
-- Returns cumulative/total progress
-- ======================================================================

DROP FUNCTION IF EXISTS get_monthly_stats();

CREATE OR REPLACE FUNCTION get_monthly_stats()
RETURNS TABLE (
  total_hassanat INTEGER,
  total_ayahs_read INTEGER,
  total_reading_time DOUBLE PRECISION,
  surahs_completed INTEGER,
  current_streak INTEGER,
  longest_streak INTEGER,
  duas_recited INTEGER,
  azkar_done INTEGER
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_ayahs_count INTEGER;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'User not authenticated';
  END IF;
  
  -- Ensure user_progress row exists
  INSERT INTO user_progress (user_id)
  VALUES (v_user_id)
  ON CONFLICT (user_id) DO NOTHING;

  -- Calculate total ayahs from the JSONB
  SELECT COALESCE(SUM(jsonb_array_length(value)), 0)::INTEGER
  INTO v_ayahs_count
  FROM user_progress up, jsonb_each(up.ayahs_read)
  WHERE up.user_id = v_user_id;

  RETURN QUERY
  SELECT 
    up.total_hassanat::INTEGER,
    v_ayahs_count,
    up.reading_time,
    COALESCE(array_length(up.surahs_read_ids, 1), 0)::INTEGER,
    up.current_streak::INTEGER,
    up.best_streak::INTEGER,
    up.duas_recited::INTEGER,
    up.azkar_recited::INTEGER
  FROM user_progress up
  WHERE up.user_id = v_user_id;
END;
$$;

GRANT EXECUTE ON FUNCTION get_monthly_stats() TO authenticated;

-- ======================================================================
-- get_stats_by_date RPC Function
-- Returns stats for a specific date
-- ======================================================================

DROP FUNCTION IF EXISTS get_stats_by_date(DATE);

CREATE OR REPLACE FUNCTION get_stats_by_date(p_day DATE)
RETURNS TABLE (
  day DATE,
  total_hassanat INTEGER,
  daily_challenges_completed INTEGER,
  ayahs_read JSONB,
  surahs_read_ids INTEGER[],
  azkar_recited INTEGER,
  duas_recited INTEGER,
  reading_time DOUBLE PRECISION,
  listening_minutes DOUBLE PRECISION
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'User not authenticated';
  END IF;

  RETURN QUERY
  SELECT 
    udp.day,
    udp.total_hassanat,
    udp.daily_challenges_completed,
    udp.ayahs_read,
    udp.surahs_read_ids,
    udp.azkar_recited,
    udp.duas_recited,
    udp.reading_time,
    udp.listening_minutes
  FROM user_daily_progress udp
  WHERE udp.user_id = v_user_id AND udp.day = p_day;
END;
$$;

GRANT EXECUTE ON FUNCTION get_stats_by_date(DATE) TO authenticated;

-- ======================================================================
-- get_last_7_days_stats RPC Function
-- Returns daily stats for the last 7 days
-- ======================================================================

DROP FUNCTION IF EXISTS get_last_7_days_stats();

CREATE OR REPLACE FUNCTION get_last_7_days_stats()
RETURNS TABLE (
  day DATE,
  date TEXT,
  label TEXT,
  total_hassanat INTEGER,
  reading_time DOUBLE PRECISION,
  ayahs_read JSONB
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'User not authenticated';
  END IF;

  RETURN QUERY
  WITH last_7_days AS (
    SELECT generate_series(
      current_date - interval '6 days', 
      current_date, 
      interval '1 day'
    )::date AS d
  )
  SELECT 
    l7d.d AS day,
    l7d.d::text AS date,
    to_char(l7d.d, 'Dy') AS label,
    COALESCE(udp.total_hassanat, 0)::INTEGER,
    COALESCE(udp.reading_time, 0)::DOUBLE PRECISION,
    COALESCE(udp.ayahs_read, '{}'::jsonb)
  FROM last_7_days l7d
  LEFT JOIN user_daily_progress udp 
    ON udp.user_id = v_user_id AND udp.day = l7d.d
  ORDER BY l7d.d ASC;
END;
$$;

GRANT EXECUTE ON FUNCTION get_last_7_days_stats() TO authenticated;

-- ======================================================================
-- get_monthly_weekly_stats RPC Function
-- Returns weekly aggregated stats for the current month
-- ======================================================================

DROP FUNCTION IF EXISTS get_monthly_weekly_stats();

CREATE OR REPLACE FUNCTION get_monthly_weekly_stats()
RETURNS TABLE (
  week_start DATE,
  total_hassanat INTEGER,
  reading_time DOUBLE PRECISION,
  ayahs_read JSONB
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_first_day_of_month DATE;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'User not authenticated';
  END IF;

  v_first_day_of_month := date_trunc('month', current_date)::date;

  RETURN QUERY
  WITH weeks AS (
    SELECT 
      v_first_day_of_month + (n * 7) AS week_start_date
    FROM generate_series(0, 4) AS n
    WHERE v_first_day_of_month + (n * 7) <= current_date
  )
  SELECT 
    w.week_start_date AS week_start,
    COALESCE(SUM(udp.total_hassanat), 0)::INTEGER,
    COALESCE(SUM(udp.reading_time), 0)::DOUBLE PRECISION,
    COALESCE(jsonb_object_agg(
      COALESCE(udp.day::text, ''), 
      COALESCE(udp.ayahs_read, '{}'::jsonb)
    ) FILTER (WHERE udp.day IS NOT NULL), '{}'::jsonb)
  FROM weeks w
  LEFT JOIN user_daily_progress udp 
    ON udp.user_id = v_user_id 
    AND udp.day >= w.week_start_date 
    AND udp.day < w.week_start_date + interval '7 days'
  GROUP BY w.week_start_date
  ORDER BY w.week_start_date ASC;
END;
$$;

GRANT EXECUTE ON FUNCTION get_monthly_weekly_stats() TO authenticated;
