# University Events Management System (MySQL)

Clean, 3NF-normalized MySQL 8.0+ database solution matching the DBMS project requirements.

## 1. Files
- `sql/01_schema.sql` — Creates `university_events` database, 5 normalized 3NF tables (`venues`, `users`, `events`, `registrations`, `feedback`), constraints, and indexes.
- `sql/02_seed_data.sql` — Inserts sample venues, users, past/ongoing/upcoming events, registrations, and feedback.
- `sql/03_views_triggers_procedures.sql` — Creates views (`v_public_events`, `v_event_feedback_stats`), triggers (`trg_check_registration_limit`, `trg_check_feedback_eligibility`), and stored procedures (`sp_register_user_for_event`, `sp_submit_feedback`).
- `sql/04_queries.sql` — Runs all required CRUD, registration, feedback, search/filter, sorting, average rating, subquery, and status-tracking queries.

## 2. 3NF Normalization Summary
1. **1NF:** All columns are atomic (`venue_name`, `building`, `full_name`, `rating`, etc.) with primary keys on every table.
2. **2NF:** Every table has a single-column surrogate primary key (`venue_id`, `user_id`, `event_id`, `registration_id`, `feedback_id`), eliminating partial dependencies. Composite uniqueness is enforced via `UNIQUE (event_id, user_id)` on `registrations` and `feedback`.
3. **3NF:** Non-key attributes depend only on their table's primary key (`venue_name` and `max_capacity` live in `venues`, not repeated in `events`; `event_status` is derived from `start_datetime`/`end_datetime` vs `NOW()` rather than stored as a redundant column).

## 3. How to Run in MySQL Workbench
Open and execute the scripts in exact order:
1. `sql/01_schema.sql`
2. `sql/02_seed_data.sql`
3. `sql/03_views_triggers_procedures.sql`
4. `sql/04_queries.sql`
