USE university_events;

CREATE OR REPLACE VIEW v_public_events AS
SELECT
    e.event_id,
    e.title,
    e.description,
    v.venue_name,
    v.building,
    u.full_name AS organizer_name,
    e.start_datetime,
    e.end_datetime,
    CASE
        WHEN NOW() < e.start_datetime THEN 'Upcoming'
        WHEN NOW() BETWEEN e.start_datetime AND e.end_datetime THEN 'Ongoing'
        ELSE 'Completed'
    END AS event_status,
    e.registration_limit,
    COUNT(CASE WHEN r.attendance_status <> 'CANCELLED' THEN 1 END) AS registered_count,
    (e.registration_limit - COUNT(CASE WHEN r.attendance_status <> 'CANCELLED' THEN 1 END)) AS spots_remaining
FROM events e
JOIN venues v ON v.venue_id = e.venue_id
JOIN users u ON u.user_id = e.organizer_id
LEFT JOIN registrations r ON r.event_id = e.event_id
GROUP BY
    e.event_id, e.title, e.description, v.venue_name, v.building,
    u.full_name, e.start_datetime, e.end_datetime, e.registration_limit;

CREATE OR REPLACE VIEW v_event_feedback_stats AS
SELECT
    e.event_id,
    e.title,
    v.venue_name,
    e.start_datetime,
    COUNT(f.feedback_id) AS total_reviews,
    ROUND(COALESCE(AVG(f.rating), 0), 2) AS avg_rating,
    COALESCE(MIN(f.rating), 0) AS min_rating,
    COALESCE(MAX(f.rating), 0) AS max_rating
FROM events e
JOIN venues v ON v.venue_id = e.venue_id
LEFT JOIN feedback f ON f.event_id = e.event_id
GROUP BY e.event_id, e.title, v.venue_name, e.start_datetime;

DELIMITER //

CREATE TRIGGER trg_check_registration_limit
BEFORE INSERT ON registrations
FOR EACH ROW
BEGIN
    DECLARE v_limit INT;
    DECLARE v_venue_cap INT;
    DECLARE v_current_count INT;

    SELECT e.registration_limit, v.max_capacity
    INTO v_limit, v_venue_cap
    FROM events e
    JOIN venues v ON v.venue_id = e.venue_id
    WHERE e.event_id = NEW.event_id;

    SELECT COUNT(*)
    INTO v_current_count
    FROM registrations
    WHERE event_id = NEW.event_id
      AND attendance_status <> 'CANCELLED';

    IF v_current_count >= LEAST(v_limit, v_venue_cap) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration failed: event capacity limit reached.';
    END IF;
END //

CREATE TRIGGER trg_check_feedback_eligibility
BEFORE INSERT ON feedback
FOR EACH ROW
BEGIN
    DECLARE v_end DATETIME;
    DECLARE v_reg_count INT;

    SELECT end_datetime INTO v_end
    FROM events
    WHERE event_id = NEW.event_id;

    IF v_end > NOW() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback failed: event has not completed yet.';
    END IF;

    SELECT COUNT(*) INTO v_reg_count
    FROM registrations
    WHERE event_id = NEW.event_id
      AND user_id = NEW.user_id
      AND attendance_status <> 'CANCELLED';

    IF v_reg_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback failed: user is not registered for this event.';
    END IF;
END //

CREATE PROCEDURE sp_register_user_for_event(
    IN p_event_id INT,
    IN p_user_id INT
)
BEGIN
    DECLARE v_end DATETIME;

    DECLARE EXIT HANDLER FOR SQLSTATE '23000'
    BEGIN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration error: user already registered or invalid event/user ID.';
    END;

    SELECT end_datetime INTO v_end
    FROM events
    WHERE event_id = p_event_id;

    IF v_end IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration error: event does not exist.';
    END IF;

    IF v_end < NOW() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration error: cannot register for a completed event.';
    END IF;

    INSERT INTO registrations (event_id, user_id, attendance_status)
    VALUES (p_event_id, p_user_id, 'REGISTERED');
END //

CREATE PROCEDURE sp_submit_feedback(
    IN p_event_id INT,
    IN p_user_id INT,
    IN p_rating TINYINT,
    IN p_comments VARCHAR(500)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLSTATE '23000'
    BEGIN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback error: duplicate submission or invalid event/user ID.';
    END;

    IF p_rating < 1 OR p_rating > 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback error: rating must be between 1 and 5.';
    END IF;

    INSERT INTO feedback (event_id, user_id, rating, comments)
    VALUES (p_event_id, p_user_id, p_rating, p_comments);
END //

DELIMITER ;
