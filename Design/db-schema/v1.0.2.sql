-- Copper Finch forward migration v1.0.2 (applies on top of v1.0.1)
-- Target: Supabase PostgreSQL. Idempotent and additive: safe to run more than once.
--
-- Why: copper-finch-api's scoped sync pull (GET /api/sync/<table>) reads
--   WHERE student_uuid = $1 AND (updated_at, <uuid>) > ($since, $after)
--   ORDER BY updated_at, <uuid> LIMIT n
-- and the admin full sync reads the same order without the owner filter. These
-- indexes match those keyset cursors so each page stays a short index range scan
-- (each request must finish within Vercel Hobby's 10 seconds). Tombstones
-- (archived rows) are pulled too, so the indexes are not partial.

-- Owner-scoped tables: per-student keyset cursor.
CREATE INDEX IF NOT EXISTS idx_terms_sync
    ON public.terms (student_uuid, updated_at, term_uuid);
CREATE INDEX IF NOT EXISTS idx_subjects_sync
    ON public.subjects (student_uuid, updated_at, subject_uuid);
CREATE INDEX IF NOT EXISTS idx_subject_grades_sync
    ON public.subject_grades (student_uuid, updated_at, grade_uuid);
CREATE INDEX IF NOT EXISTS idx_target_grade_plans_sync
    ON public.target_grade_plans (student_uuid, updated_at, plan_uuid);
CREATE INDEX IF NOT EXISTS idx_work_items_sync
    ON public.work_items (student_uuid, updated_at, work_uuid);
CREATE INDEX IF NOT EXISTS idx_focus_sessions_sync
    ON public.focus_sessions (student_uuid, updated_at, session_uuid);
CREATE INDEX IF NOT EXISTS idx_focus_session_intervals_sync
    ON public.focus_session_intervals (student_uuid, updated_at, interval_uuid);

-- Public reference tables and the admin-only feedback pull: global cursor.
CREATE INDEX IF NOT EXISTS idx_grading_setups_sync
    ON public.grading_setups (updated_at, setup_uuid);
CREATE INDEX IF NOT EXISTS idx_grading_setup_grades_sync
    ON public.grading_setup_grades (updated_at, grade_uuid);
CREATE INDEX IF NOT EXISTS idx_feedback_reports_sync
    ON public.feedback_reports (updated_at, report_uuid);

-- The older (student_uuid, updated_at) index on terms is now covered by idx_terms_sync.
-- It is kept here and can be dropped in a later migration once this one is applied.
