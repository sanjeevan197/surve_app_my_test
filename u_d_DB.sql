-- ==========================
-- Database
-- ==========================
CREATE DATABASE IF NOT EXISTS survey_app
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;
USE survey_app;

-- 1. Clients
CREATE TABLE IF NOT EXISTS clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    description TEXT NULL,
    is_active TINYINT(1) DEFAULT 1,
    password VARCHAR(255) NOT NULL,   -- hashed password
    profile VARCHAR(255) NULL,        -- profile image URL/path
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Users
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NULL,   -- NULL if super_admin
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    education VARCHAR(150) NULL,
    native_city VARCHAR(100) NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20),
    gender ENUM('male','female','other') DEFAULT 'other',
    role ENUM('super_admin','admin','surveyor') NOT NULL,
    password VARCHAR(255) NOT NULL,   -- hashed password
    profile VARCHAR(255) NULL,        -- profile image URL/path
    is_active TINYINT(1) DEFAULT 1,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Surveys
CREATE TABLE IF NOT EXISTS surveys (
    survey_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    status ENUM('complete','in_progress','not_started') DEFAULT 'not_started',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Survey Questions
CREATE TABLE IF NOT EXISTS survey_questions (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    question_type ENUM('text','single_choice','multiple_choice') NOT NULL,
    question_text TEXT NOT NULL,
    options JSON NULL,  -- options only for choice-based
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Questions ↔ Surveys (mapping)
CREATE TABLE IF NOT EXISTS client_questions_survey_map (
    client_id INT NOT NULL,
    survey_id INT NOT NULL,
    question_id INT NOT NULL,
    PRIMARY KEY (client_id, survey_id, question_id),
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE,
    FOREIGN KEY (survey_id) REFERENCES surveys(survey_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES survey_questions(question_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Survey ↔ Users ↔ Clients (assignments)
CREATE TABLE IF NOT EXISTS client_user_survey_map (
    client_id INT NOT NULL,
    survey_id INT NOT NULL,
    user_id INT NOT NULL,
    PRIMARY KEY (client_id, survey_id, user_id),
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE,
    FOREIGN KEY (survey_id) REFERENCES surveys(survey_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================
-- Stored Procedure to create dynamic response table
-- ==========================
DELIMITER $$

CREATE PROCEDURE sp_create_survey_responses_table(IN p_client_id INT)
BEGIN
    DECLARE tbl_name VARCHAR(255);

    -- Build table name dynamically
    SET tbl_name = CONCAT("C_",p_client_id,'_survey_responses');

    -- Create SQL for dynamic table
    SET @sql = CONCAT('
        CREATE TABLE IF NOT EXISTS ', tbl_name, ' (
            client_id INT NOT NULL,
            survey_id INT NOT NULL,
            user_id INT NOT NULL,
            question_id INT NOT NULL,
            constitution VARCHAR(100) NOT NULL,
            area VARCHAR(100) NOT NULL,
            booth_number VARCHAR(100),
            geocode POINT,
            submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

            PRIMARY KEY (client_id, survey_id, user_id, question_id),

            FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE,
            FOREIGN KEY (survey_id) REFERENCES surveys(survey_id) ON DELETE CASCADE,
            FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
            FOREIGN KEY (question_id) REFERENCES survey_questions(question_id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ');

    -- Execute SQL
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END $$

DELIMITER ;

-- ==========================
-- Example Call
-- ==========================
-- This will create a new table named survey_responses_11
CALL sp_create_survey_responses_table(11);
CALL sp_create_survey_responses_table(11);
CALL sp_create_survey_responses_table(12);
