USE university_events;

SELECT
    event_id,
    title,
    venue_name,
    building,
    organizer_name,
    start_datetime,
    end_datetime,
    event_status,
    spots_remaining
FROM v_public_events
WHERE event_status = 'Upcoming'
ORDER BY start_datetime ASC;

INSERT INTO users (full_name, email, department, role)
VALUES ('Sara Qureshi', 'sara.qureshi@student.iqra.edu.pk', 'Data Science', 'STUDENT');

UPDATE users
SET department = 'Artificial Intelligence'
WHERE email = 'sara.qureshi@student.iqra.edu.pk';

INSERT INTO events (title, description, venue_id, organizer_id, start_datetime, end_datetime, registration_limit)
VALUES (
    'Cloud Native Workshop',
    'Introduction to containers and relational cloud databases.',
    2,
    1,
    DATE_ADD(NOW(), INTERVAL 25 DAY),
    DATE_ADD(DATE_ADD(NOW(), INTERVAL 25 DAY), INTERVAL 3 HOUR),
    80
);

UPDATE events
SET registration_limit = 90
WHERE title = 'Cloud Native Workshop';

DELETE FROM events
WHERE title = 'Cloud Native Workshop';

DELETE FROM users
WHERE email = 'sara.qureshi@student.iqra.edu.pk';

CALL sp_register_user_for_event(4, 8);

SELECT
    r.registration_id,
    e.title,
    u.full_name,
    r.attendance_status,
    r.registered_at
FROM registrations r
JOIN events e ON e.event_id = r.event_id
JOIN users u ON u.user_id = r.user_id
WHERE r.event_id = 4;

CALL sp_submit_feedback(1, 8, 5, 'Very helpful hands-on SQL session.');

SELECT
    f.feedback_id,
    e.title,
    u.full_name,
    f.rating,
    f.comments,
    f.submitted_at
FROM feedback f
JOIN events e ON e.event_id = f.event_id
JOIN users u ON u.user_id = f.user_id
WHERE f.event_id = 1
ORDER BY f.submitted_at DESC;

SELECT
    e.event_id,
    e.title,
    v.venue_name,
    e.start_datetime,
    e.end_datetime
FROM events e
JOIN venues v ON v.venue_id = e.venue_id
WHERE e.title LIKE '%Tech%'
   OR v.venue_name LIKE '%Auditorium%'
ORDER BY e.start_datetime ASC;

SELECT
    e.event_id,
    e.title,
    v.venue_name,
    e.start_datetime
FROM events e
JOIN venues v ON v.venue_id = e.venue_id
ORDER BY v.venue_name ASC, e.start_datetime ASC;

SELECT
    e.event_id,
    e.title,
    COUNT(f.feedback_id) AS review_count,
    ROUND(AVG(f.rating), 2) AS average_rating
FROM events e
JOIN feedback f ON f.event_id = e.event_id
WHERE e.end_datetime < NOW()
GROUP BY e.event_id, e.title
ORDER BY average_rating DESC;

SELECT
    event_id,
    title,
    venue_name,
    total_reviews,
    avg_rating,
    min_rating,
    max_rating
FROM v_event_feedback_stats
ORDER BY avg_rating DESC, total_reviews DESC;

SELECT
    e.event_id,
    e.title,
    (SELECT ROUND(AVG(f.rating), 2) FROM feedback f WHERE f.event_id = e.event_id) AS event_avg_rating
FROM events e
WHERE e.end_datetime < NOW()
  AND (SELECT AVG(f.rating) FROM feedback f WHERE f.event_id = e.event_id) >= (
      SELECT AVG(rating) FROM feedback
  );

SELECT
    e.event_id,
    e.title,
    e.start_datetime,
    e.end_datetime,
    CASE
        WHEN NOW() < e.start_datetime THEN 'Upcoming'
        WHEN NOW() BETWEEN e.start_datetime AND e.end_datetime THEN 'Ongoing'
        ELSE 'Completed'
    END AS current_status
FROM events e
ORDER BY e.start_datetime ASC;
