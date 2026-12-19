
----------------------------------------------
-- Please Executr the full database at once --
----------------------------------------------

DROP DATABASE IF EXISTS travel_sri_lanka;
CREATE DATABASE travel_sri_lanka;
USE travel_sri_lanka;

-- Create Users Table (Matching your User model)
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    role ENUM('USER', 'ADMIN') DEFAULT 'USER',
    profile_pic LONGBLOB,
    profile_image_data LONGBLOB,
    profile_pic_path VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role)
);

-- Create Blog Posts Table (Matching your Blog model)
CREATE TABLE blog_posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    admin_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    image_blob LONGBLOB,
    image_data LONGBLOB,
    image_path VARCHAR(500),
    status ENUM('DRAFT', 'PUBLISHED', 'ARCHIVED') DEFAULT 'DRAFT',
    views INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_created (created_at)
);

-- Create Comments Table
CREATE TABLE comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES blog_posts(post_id) ON DELETE CASCADE,
    INDEX idx_post (post_id),
    INDEX idx_created (created_at)
);

-- Create Likes Table
CREATE TABLE likes (
    like_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES blog_posts(post_id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_post (user_id, post_id),
    INDEX idx_post (post_id)
);

-- Create Ratings Table
CREATE TABLE ratings (
    rating_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    rating_value INT NOT NULL CHECK (rating_value BETWEEN 1 AND 5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES blog_posts(post_id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_post_rating (user_id, post_id),
    INDEX idx_post (post_id)
);

-- Create Applications Table
CREATE TABLE applications (
    app_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    application_type VARCHAR(100) NOT NULL DEFAULT 'General Inquiry',
    details TEXT,
    name VARCHAR(200),
    email VARCHAR(255),
    phone VARCHAR(20),
    nationality VARCHAR(100),
    passport_number VARCHAR(50),
    travel_dates VARCHAR(200),
    arrival_date DATE,
    departure_date DATE,
    group_size INT,
    accommodation_type VARCHAR(100),
    activities TEXT,
    budget VARCHAR(100),
    transportation VARCHAR(100),
    special_requests TEXT,
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED') DEFAULT 'PENDING',
    admin_notes TEXT,
    payment_status VARCHAR(50) DEFAULT 'PENDING',
    reference_number VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_created (created_at)
);

-- Create Contacts Table
CREATE TABLE contacts (
    contact_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    subject VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    status ENUM('NEW', 'READ', 'REPLIED') DEFAULT 'NEW',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_created (created_at)
);

-- Insert Admin Users (ALL with plain text password: admin123)
INSERT INTO users (email, password_hash, first_name, last_name, phone, role) VALUES
-- Admin 1: Super Admin
('admin@travelsrilanka.com', 'admin123', 'Super', 'Admin', '+94111234567', 'ADMIN'),
-- Admin 2: Content Manager
('content@travelsrilanka.com', 'admin123', 'Emma', 'Johnson', '+94112234567', 'ADMIN'),
-- Admin 3: Support Admin
('support@travelsrilanka.com', 'admin123', 'David', 'Smith', '+94113334567', 'ADMIN'),
-- Regular User 1
('john@example.com', 'admin123', 'John', 'Doe', '+94771234567', 'USER'),
-- Regular User 2
('sarah@example.com', 'admin123', 'Sarah', 'Williams', '+94772234567', 'USER'),
-- Regular User 3
('mike@example.com', 'admin123', 'Mike', 'Brown', '+94773334567', 'USER');

-- Insert Sample Blog Posts
INSERT INTO blog_posts (admin_id, title, content, status, image_path) VALUES
(1, 'Discover the Ancient Wonders of Sigiriya', 'Sigiriya, also known as Lion Rock, stands majestically in the heart of Sri Lanka as one of the most remarkable archaeological sites in the world. This ancient rock fortress, rising 200 meters above the surrounding plains, offers visitors a journey through time and breathtaking panoramic views.', 'PUBLISHED', '/uploads/blog/sigiriya.jpg'),
(2, 'Exploring Sri Lanka''s Cultural Triangle', 'The Cultural Triangle of Sri Lanka encompasses the ancient cities of Anuradhapura, Polonnaruwa, and Kandy. This sacred region houses some of the most significant Buddhist temples, ancient ruins, and cultural treasures that tell the story of Sri Lanka''s rich heritage.', 'PUBLISHED', '/uploads/blog/cultural-triangle.jpg'),
(3, 'Paradise Found: The Pristine Beaches of the South Coast', 'Sri Lanka''s southern coastline boasts some of the most beautiful beaches in the Indian Ocean. From the golden sands of Unawatuna to the pristine shores of Mirissa, each beach offers its own unique charm and unforgettable experiences.', 'PUBLISHED', '/uploads/blog/beaches.jpg'),
(1, 'Hill Country Adventures: Tea Plantations and Waterfalls', 'The hill country of Sri Lanka offers cool climate, stunning landscapes, and world-famous tea plantations. Visit Nuwara Eliya, known as Little England, and experience the beauty of rolling hills covered in lush green tea bushes.', 'PUBLISHED', '/uploads/blog/tea-plantations.jpg'),
(2, 'Wildlife Safari in Yala National Park', 'Yala National Park is Sri Lanka''s most visited wildlife sanctuary, home to leopards, elephants, sloth bears, and hundreds of bird species. Experience an authentic safari adventure in this biodiverse paradise.', 'DRAFT', '/uploads/blog/yala.jpg'),
(3, 'Culinary Journey Through Sri Lankan Cuisine', 'From spicy curries to sweet desserts, Sri Lankan cuisine is a feast for the senses. Discover the unique flavors and cooking techniques that make this island''s food culture so special.', 'PUBLISHED', '/uploads/blog/food.jpg');

-- nsert Sample Comments
INSERT INTO comments (user_id, post_id, content) VALUES
(4, 1, 'Great article! I visited Sigiriya last year and it was amazing.'),
(5, 1, 'The sunset view from the top is breathtaking.'),
(6, 2, 'I loved visiting the Temple of the Tooth in Kandy.'),
(4, 3, 'Mirissa beach is paradise on earth!'),
(5, 4, 'The train ride through tea plantations is a must-do.'),
(6, 5, 'Can''t wait to see the leopards in Yala!');

-- Insert Sample Likes
INSERT INTO likes (user_id, post_id) VALUES
(4, 1), (4, 2), (4, 3),
(5, 1), (5, 4), (5, 6),
(6, 2), (6, 3), (6, 5);

-- Insert Sample Ratings
INSERT INTO ratings (user_id, post_id, rating_value) VALUES
(4, 1, 5), (4, 2, 4), (4, 3, 5),
(5, 1, 5), (5, 4, 4), (5, 6, 5),
(6, 2, 4), (6, 3, 5), (6, 5, 4);

-- Insert Sample Applications (with ALL columns populated)
INSERT INTO applications (
    user_id, application_type, details, name, email, phone, 
    nationality, passport_number, travel_dates, group_size, 
    accommodation_type, activities, budget, transportation, 
    special_requests, status, admin_notes, payment_status, reference_number
) VALUES
(4, 'Cultural Tours', 'Interested in visiting ancient temples and cultural sites', 
 'John Doe', 'john@example.com', '+94771234567', 'American', 'P12345678',
 '2024-03-15 to 2024-03-25', 2, 'Hotel', 'Temple visits, cultural shows', 
 'Premium', 'Private Car', 'We are interested in ancient Buddhist temples.', 
 'PENDING', 'High priority customer', 'PENDING', 'APP000001'),
 
(5, 'Beach Holidays', 'Family vacation with kids', 
 'Sarah Williams', 'sarah@example.com', '+94772234567', 'British', 'UK87654321',
 '2024-04-10 to 2024-04-20', 4, 'Resort', 'Beach activities, snorkeling', 
 'Standard', 'Minivan', 'Family with 2 children, need connecting rooms.', 
 'APPROVED', 'Confirmed booking', 'PAID', 'APP000002'),
 
(6, 'Wildlife Safari', 'Photography focused safari', 
 'Mike Brown', 'mike@example.com', '+94773334567', 'Australian', 'AU11223344',
 '2024-05-05 to 2024-05-12', 1, 'Safari Camp', 'Morning and evening safaris', 
 'Budget', 'Shared Transport', 'Photography enthusiast, early morning safaris preferred.', 
 'REJECTED', 'No availability', 'REFUNDED', 'APP000003');

-- Insert Sample Contact Messages
INSERT INTO contacts (first_name, last_name, email, phone, subject, message) VALUES
('Jane', 'Smith', 'jane@example.com', '+94777654321', 'Tour Inquiry', 'I would like more information about your coastal tours.'),
('Robert', 'Wilson', 'robert@example.com', '+94778654321', 'Group Booking', 'Planning a corporate retreat for 20 people in July.'),
('Lisa', 'Chen', 'lisa@example.com', '+94779654321', 'Custom Package', 'Looking for a honeymoon package with private villa.');

-- VERIFY EVERYTHING
SELECT '=== USERS ===' as '';
SELECT user_id, email, first_name, last_name, role FROM users;

SELECT '=== BLOG POSTS ===' as '';
SELECT post_id, title, status FROM blog_posts;

SELECT '=== APPLICATIONS ===' as '';
SELECT app_id, name, email, application_type, status, reference_number FROM applications;

SELECT '=== TABLE STRUCTURES ===' as '';
SELECT 
    TABLE_NAME,
    COUNT(*) as column_count
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_SCHEMA = 'travel_sri_lanka'
GROUP BY TABLE_NAME;

SELECT '=== APPLICATIONS COLUMNS ===' as '';
SELECT ORDINAL_POSITION, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'applications' 
AND TABLE_SCHEMA = 'travel_sri_lanka'
ORDER BY ORDINAL_POSITION;

ALTER TABLE applications CHANGE COLUMN application_name name VARCHAR(200);

---------------------------------------------
--	DEBUGING --
----------------------------------------------

USE travel_sri_lanka;

-- 1. Add columns with error handling
-- For applications table
ALTER TABLE applications ADD COLUMN name VARCHAR(200);
ALTER TABLE applications ADD COLUMN email VARCHAR(255);
ALTER TABLE applications ADD COLUMN phone VARCHAR(20);
ALTER TABLE applications ADD COLUMN details TEXT;

-- For contacts table
ALTER TABLE contacts ADD COLUMN name VARCHAR(200);

-- Update data
UPDATE applications a
JOIN users u ON a.user_id = u.user_id
SET 
    a.name = CONCAT(u.first_name, ' ', u.last_name),
    a.email = u.email,
    a.phone = u.phone,
    a.details = 'Travel application'
WHERE a.name IS NULL OR a.email IS NULL;

UPDATE contacts 
SET name = CONCAT(first_name, ' ', last_name) 
WHERE name IS NULL;

-- Verify
SELECT 'Database fixed!' as message;
----------------

-- UPADTING USER TABLE

ALTER TABLE users 
ADD COLUMN gender ENUM('MALE', 'FEMALE', 'OTHER', 'PREFER_NOT_TO_SAY') DEFAULT 'PREFER_NOT_TO_SAY',
ADD COLUMN country VARCHAR(100),
ADD COLUMN date_of_birth DATE;



USE travel_sri_lanka;

USE travel_sri_lanka;

-- Move all data to profile_image_data column
UPDATE users 
SET profile_image_data = profile_pic 
WHERE profile_image_data IS NULL AND profile_pic IS NOT NULL;

-- Copy data from profile_image_data to profile_pic for consistency
UPDATE users 
SET profile_pic = profile_image_data 
WHERE profile_pic IS NULL AND profile_image_data IS NOT NULL;

-- Standardize all paths to use /image?userId=X format
UPDATE users 
SET profile_pic_path = CONCAT('/image?userId=', user_id)
WHERE profile_image_data IS NOT NULL;

-- For users with no image, set a sensible default
UPDATE users 
SET profile_pic_path = '/images/default-avatar.svg'
WHERE profile_image_data IS NULL;

-- Verify the fix
SELECT 
    user_id,
    first_name,
    email,
    profile_pic_path,
    CASE 
        WHEN LENGTH(profile_image_data) > 0 THEN CONCAT('Yes (', LENGTH(profile_image_data), ' bytes)')
        ELSE 'No'
    END as has_image_data,
    CASE 
        WHEN LENGTH(profile_pic) > 0 THEN CONCAT('Yes (', LENGTH(profile_pic), ' bytes)')
        ELSE 'No'
    END as has_old_pic
FROM users
ORDER BY user_id;


---------------------------------------

USE travel_sri_lanka;

-- Copy data from profile_pic to profile_image_data for User 8
UPDATE users 
SET profile_image_data = profile_pic 
WHERE user_id = 8 AND (profile_image_data IS NULL OR LENGTH(profile_image_data) = 0);

-- Standardize ALL paths to use the servlet URL
UPDATE users 
SET profile_pic_path = CONCAT('/profile-image?userId=', user_id)
WHERE profile_image_data IS NOT NULL OR profile_pic IS NOT NULL;

-- Clear old profile_pic data (optional)
-- UPDATE users SET profile_pic = NULL WHERE profile_pic IS NOT NULL;

-- Verify the fix
SELECT 
    user_id,
    first_name,
    email,
    profile_pic_path as new_path,
    CASE 
        WHEN LENGTH(profile_image_data) > 0 THEN CONCAT('Yes (', LENGTH(profile_image_data), ' bytes)')
        ELSE 'No'
    END as has_image_data
FROM users
ORDER BY user_id;

---------------------------

USE travel_sri_lanka;

-- FIX 1: Copy all images to profile_image_data column
UPDATE users 
SET profile_image_data = profile_pic 
WHERE (profile_image_data IS NULL OR LENGTH(profile_image_data) = 0) 
  AND profile_pic IS NOT NULL;

-- FIX 2: Update ALL paths to use the correct servlet URL
UPDATE users 
SET profile_pic_path = CONCAT('/profile-image?userId=', user_id);

-- FIX 3: Verify the fix
SELECT 
    user_id,
    first_name,
    email,
    profile_pic_path,
    CASE 
        WHEN LENGTH(profile_image_data) > 0 THEN '✅ HAS IMAGE'
        ELSE '❌ NO IMAGE'
    END as status,
    LENGTH(profile_image_data) as image_size
FROM users
ORDER BY user_id;