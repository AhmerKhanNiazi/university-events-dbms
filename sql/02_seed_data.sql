USE university_events;

INSERT INTO venues (venue_name, building, max_capacity) VALUES
('Main Auditorium', 'Academic Block A', 300),
('Seminar Hall 1', 'CS & IT Building', 120),
('Innovation Lab', 'Engineering Block C', 60),
('Central Lawn', 'Campus Grounds', 500);

INSERT INTO users (full_name, email, department, role) VALUES
('Dr. Ayesha Khan', 'ayesha.khan@iqra.edu.pk', 'Computer Science', 'ORGANIZER'),
('Prof. Bilal Ahmed', 'bilal.ahmed@iqra.edu.pk', 'Software Engineering', 'ORGANIZER'),
('Dr. Sana Tariq', 'sana.tariq@iqra.edu.pk', 'Business Administration', 'FACULTY'),
('Ali Raza', 'ali.raza@student.iqra.edu.pk', 'Computer Science', 'STUDENT'),
('Fatima Noor', 'fatima.noor@student.iqra.edu.pk', 'Computer Science', 'STUDENT'),
('Hamza Siddiqui', 'hamza.siddiqui@student.iqra.edu.pk', 'Software Engineering', 'STUDENT'),
('Zainab Malik', 'zainab.malik@student.iqra.edu.pk', 'Business Administration', 'STUDENT'),
('Usman Farooq', 'usman.farooq@student.iqra.edu.pk', 'Computer Science', 'STUDENT');

INSERT INTO events (title, description, venue_id, organizer_id, start_datetime, end_datetime, registration_limit) VALUES
('Database Design Bootcamp', 'Hands-on workshop on normalization and SQL indexing.', 2, 1, DATE_SUB(NOW(), INTERVAL 15 DAY), DATE_ADD(DATE_SUB(NOW(), INTERVAL 15 DAY), INTERVAL 3 HOUR), 100),
('Annual Tech Symposium', 'Keynote talks and student project showcase.', 1, 2, DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_ADD(DATE_SUB(NOW(), INTERVAL 7 DAY), INTERVAL 5 HOUR), 250),
('AI & Cloud Live Hackathon', 'Ongoing 24-hour university coding competition.', 3, 1, DATE_SUB(NOW(), INTERVAL 2 HOUR), DATE_ADD(NOW(), INTERVAL 6 HOUR), 50),
('Cybersecurity Awareness Seminar', 'Best practices for securing web and database systems.', 2, 1, DATE_ADD(NOW(), INTERVAL 5 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 5 DAY), INTERVAL 2 HOUR), 100),
('Spring Career Fair', 'Meet recruiters from leading software houses.', 4, 2, DATE_ADD(NOW(), INTERVAL 12 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 12 DAY), INTERVAL 6 HOUR), 450),
('Startup Pitch Night', 'Student entrepreneurs pitch their ideas to judges.', 1, 2, DATE_ADD(NOW(), INTERVAL 20 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 20 DAY), INTERVAL 3 HOUR), 200);

INSERT INTO registrations (event_id, user_id, attendance_status) VALUES
(1, 4, 'ATTENDED'),
(1, 5, 'ATTENDED'),
(1, 6, 'ATTENDED'),
(1, 8, 'ATTENDED'),
(2, 4, 'ATTENDED'),
(2, 5, 'ATTENDED'),
(2, 7, 'ATTENDED'),
(2, 8, 'ATTENDED'),
(3, 4, 'REGISTERED'),
(3, 6, 'REGISTERED'),
(4, 5, 'REGISTERED'),
(4, 7, 'REGISTERED'),
(5, 4, 'REGISTERED'),
(5, 8, 'REGISTERED');

INSERT INTO feedback (event_id, user_id, rating, comments) VALUES
(1, 4, 5, 'Very clear explanation of 3NF and SQL joins.'),
(1, 5, 4, 'Great practical examples, could use more time for Q&A.'),
(1, 6, 5, 'Best technical workshop this semester.'),
(2, 4, 4, 'Well organized symposium with strong industry speakers.'),
(2, 5, 5, 'Inspiring student projects and smooth registration.'),
(2, 7, 3, 'Good event, audio in the back rows was slightly low.'),
(2, 8, 4, 'Informative sessions on modern database tools.');
