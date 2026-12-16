-- Copper Finch forward migration v1.0.3 (applies on top of v1.0.2)
-- Target: Supabase PostgreSQL. Idempotent and additive: safe to run more than once.
--
-- Why: the Akadi app gains a weekly class schedule and to-dos that span days or
-- take a set time. See db-design-choices.md section 11.
--   1. work_items.end_date: a task or deadline may run until a later day.
--   2. work_items.length_minutes: a timed task may take a set number of minutes.
--   3. class_times: one row per class meeting pattern (subject, weekdays, start,
--      length, room, reminder), owned per student like every other student table.
-- Existing rows are untouched: the new work_items columns are NULL, which every
-- new check accepts, so older clients keep syncing unchanged.
--
-- Apply this migration before deploying copper-finch-api code that reads these
-- columns or the class_times table.

BEGIN;

-- 1 and 2. Multi-day and timed to-dos -------------------------------------------

ALTER TABLE public.work_items ADD COLUMN IF NOT EXISTS end_date date;
ALTER TABLE public.work_items ADD COLUMN IF NOT EXISTS length_minutes integer;

-- end_date: only tasks and deadlines, and only after the item's due day.
-- A date-only item compares with due_date. A timed item's day depends on the
-- student's time zone, which a check constraint cannot read, so it compares with
-- the earliest calendar day due_at falls on anywhere (UTC-12). That never rejects
-- a valid row; the app enforces the exact local-day rule.
ALTER TABLE public.work_items DROP CONSTRAINT IF EXISTS work_items_end_date_check;
ALTER TABLE public.work_items ADD CONSTRAINT work_items_end_date_check CHECK (
    end_date IS NULL
    OR (
        item_type IN ('task', 'deadline')
        AND (due_date IS NULL OR end_date > due_date)
        AND (
            due_at IS NULL
            OR end_date > ((due_at AT TIME ZONE 'UTC') - interval '12 hours')::date
        )
    )
);

-- length_minutes: only timed tasks, 1 to 1440 minutes. Keeping the to-do inside
-- its local day is enforced by the app (it needs the student's time zone).
ALTER TABLE public.work_items DROP CONSTRAINT IF EXISTS work_items_length_check;
ALTER TABLE public.work_items ADD CONSTRAINT work_items_length_check CHECK (
    length_minutes IS NULL
    OR (
        item_type = 'task'
        AND due_at IS NOT NULL
        AND length_minutes BETWEEN 1 AND 1440
    )
);

-- 3. Weekly class schedule ------------------------------------------------------

-- days: ISO weekdays 1 (Monday) to 7 (Sunday), at least one, no repeats, no NULLs.
-- A CHECK constraint cannot hold a subquery, so the rule lives in this function.
CREATE OR REPLACE FUNCTION public.class_days_valid(days smallint[])
RETURNS boolean
LANGUAGE sql
IMMUTABLE
SET search_path = pg_catalog
AS $$
    SELECT COALESCE(
        array_ndims(days) = 1
        AND cardinality(days) BETWEEN 1 AND 7
        AND array_position(days, NULL) IS NULL
        AND days <@ ARRAY[1, 2, 3, 4, 5, 6, 7]::smallint[]
        AND cardinality(days) = (SELECT count(DISTINCT d) FROM unnest(days) AS d),
        false
    );
$$;

CREATE TABLE IF NOT EXISTS public.class_times (
    id bigint GENERATED ALWAYS AS IDENTITY,
    class_uuid uuid NOT NULL UNIQUE DEFAULT extensions.gen_random_uuid(),
    student_uuid uuid NOT NULL,
    subject_uuid uuid NOT NULL,
    days smallint[] NOT NULL,
    start_minute integer NOT NULL,
    length_minutes integer NOT NULL,
    room text,
    remind_minutes integer,
    created_by uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    archived_at timestamptz,
    CONSTRAINT class_times_pkey PRIMARY KEY (id),
    CONSTRAINT class_times_days_check CHECK (public.class_days_valid(days)),
    CONSTRAINT class_times_start_check CHECK (start_minute BETWEEN 0 AND 1439),
    CONSTRAINT class_times_length_check CHECK (
        length_minutes BETWEEN 15 AND 1440
        AND start_minute + length_minutes <= 1440
    ),
    CONSTRAINT class_times_room_check
        CHECK (room IS NULL OR char_length(room) <= 80),
    CONSTRAINT class_times_remind_check
        CHECK (remind_minutes IS NULL OR remind_minutes BETWEEN 0 AND 120)
);

-- Scoped sync pull keyset (same shape as the v1.0.2 indexes) and the subject lookup.
CREATE INDEX IF NOT EXISTS idx_class_times_sync
    ON public.class_times (student_uuid, updated_at, class_uuid);
CREATE INDEX IF NOT EXISTS idx_class_times_subject
    ON public.class_times (subject_uuid) WHERE archived_at IS NULL;

-- Attribution, as on every other student table.
DROP TRIGGER IF EXISTS set_client_attribution ON public.class_times;
CREATE TRIGGER set_client_attribution BEFORE INSERT ON public.class_times
    FOR EACH ROW EXECUTE FUNCTION public.set_client_attribution();

-- Row-level security: a student reads and writes only their own class times.
ALTER TABLE public.class_times ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS class_times_own ON public.class_times;
CREATE POLICY class_times_own ON public.class_times FOR ALL TO authenticated
    USING (student_uuid = auth.uid())
    WITH CHECK (student_uuid = auth.uid());

-- copper-finch-api uses the service_role key (v1.0.1). Default privileges should
-- already cover a new table; grant explicitly in case another role created it.
GRANT SELECT, INSERT, UPDATE, DELETE ON public.class_times TO service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO service_role;

-- Account deletion also removes the student's class times (system requirement 5).
-- Same function as v1.0.0 with class_times added before subjects.
CREATE OR REPLACE FUNCTION public.delete_auth_user_data()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    DELETE FROM public.feedback_reports WHERE student_uuid = OLD.id;
    DELETE FROM public.focus_session_intervals WHERE student_uuid = OLD.id;
    DELETE FROM public.focus_sessions WHERE student_uuid = OLD.id;
    DELETE FROM public.work_items WHERE student_uuid = OLD.id;
    DELETE FROM public.class_times WHERE student_uuid = OLD.id;
    DELETE FROM public.target_grade_plans WHERE student_uuid = OLD.id;
    DELETE FROM public.subject_grades WHERE student_uuid = OLD.id;
    DELETE FROM public.subjects WHERE student_uuid = OLD.id;
    DELETE FROM public.terms WHERE student_uuid = OLD.id;
    RETURN OLD;
END;
$$;

COMMIT;
