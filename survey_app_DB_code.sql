CREATE DATABASE survey_app_first;
USE survey_app_first;

-- 1. Clients table
CREATE TABLE clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    subscription_details TEXT NULL,   -- optional subscription info
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Users table
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NULL,   -- NULL if super_admin
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    alternate_phone VARCHAR(20),
    gender ENUM('male','female','other') DEFAULT 'other',
    role ENUM('super_admin','admin','surveyor') NOT NULL,
    is_active TINYINT(1) DEFAULT 1,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE
);

-- 3. Surveys table
CREATE TABLE surveys (
    survey_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    questions JSON NOT NULL,   -- all questions stored in one column
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE
);



-- 4. Survey Questions table (JSON-based)
CREATE TABLE survey_questions (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    survey_id INT NOT NULL,
    question_type ENUM('text','single_choice','multiple_choice') NOT NULL,
    question_text TEXT NOT NULL,
    options JSON NULL,   -- store options in JSON if applicable
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (survey_id) REFERENCES surveys(survey_id) ON DELETE CASCADE
);

-- 5. Survey Responses table
CREATE TABLE survey_responses (
    survey_id INT NOT NULL,
    user_id INT NOT NULL,            -- surveyor who submitted
    question_id INT NOT NULL,        -- question answered
    answer_text TEXT,                -- free text or option text
    constitution VARCHAR(100) NOT NULL,
    area VARCHAR(100) NOT NULL,
    booth_number VARCHAR(100),       -- optional
    geocode POINT,                   -- combined latitude/longitude
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Composite primary key
    PRIMARY KEY (survey_id, user_id, question_id),

    -- Foreign keys
    FOREIGN KEY (survey_id) REFERENCES surveys(survey_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES survey_questions(question_id) ON DELETE CASCADE
);


-- 1. Rename phone → phone_number
ALTER TABLE users
CHANGE COLUMN phone phone_number VARCHAR(20);

-- 2. Drop alternate_phone if not needed
ALTER TABLE users
DROP COLUMN alternate_phone;

-- 3. Add education and current_city
ALTER TABLE users
ADD COLUMN education VARCHAR(150) NULL AFTER last_name,
ADD COLUMN current_city VARCHAR(100) NULL AFTER education;


-- --- If question_type = 'text' → normal text question.

-- If question_type = 'single_choice' or multiple_choice → this question will have child rows (option type).

-- If question_type = 'option' → that row represents an option, linked by parent_question_id.