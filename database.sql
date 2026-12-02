
CREATE TYPE application_status AS ENUM (
'Applied',
'OA',
'Interview',
'Final Round',
'Rejected',
'Offer'
) ;


CREATE TABLE applications (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company TEXT NOT NULL,
    role TEXT NOT NULL,
    status application_status NOT NULL,
    apply_date DATE NOT NULL DEFAULT CURRENT_DATE,
    job_url TEXT,
    location TEXT,
    pay TEXT,
    job_description TEXT
);


INSERT INTO applications(company, role, status)
VALUES
       ('META', 'SWE', 'Applied'),
       ('APPLE', 'SWE', 'Applied');

WITH cte AS (SELECT company,
                    role,
                    apply_date,
                    COUNT(*) over (PARTITION BY company ORDER BY apply_date) AS running_application_count
             FROM applications)

SELECT * FROM cte



SELECT
    company,
    apply_date,
    lag(apply_date) OVER(partition by company ORDER BY apply_date) AS previous_apply_date,
    apply_date - lag(apply_date) OVER(partition by company ORDER BY apply_date) AS days_since_previous
FROM applications


EXPLAIN ANALYZE
SELECT *
FROM applications
ORDER BY apply_date DESC;

CREATE TABLE application_status_history(
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    status application_status NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    application_id BIGINT NOT NULL,
    CONSTRAINT fk_application FOREIGN KEY (application_id) REFERENCES applications(id) ON DELETE CASCADE
);

WITH cte AS (SELECT company,
                    role,
                    a.apply_date AS apply_date,
                    h.changed_at AS interview_changed_at
             FROM applications a
                      JOIN application_status_history h on a.id = h.application_id
             WHERE h.status = 'Interview')

SELECT
    company,
    avg(interview_changed_at::date - apply_date)
FROM cte
GROUP BY company


WITH cte AS (
    SELECT
        application_id,
        min(changed_at) AS first_interview_at
    FROM application_status_history WHERE status = 'Interview'
    GROUP BY application_id
)
WITH cte2 AS (
SELECT
    company,
    role,
    applications.apply_date,
    cte.first_interview_at,
    first_interview_at::date - apply_date AS days_to_first_interview
    FROM applications JOIN cte on applications.id = cte.application_id
)
SELECT
    company,
    avg(days_to_first_interview)
FROM cte2
GROUP BY company

SELECT * FROM alembic_version;