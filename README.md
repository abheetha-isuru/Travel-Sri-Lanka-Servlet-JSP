# Travel Sri Lanka – Java Servlet & JSP Web Application

A travel agency web application developed using Java Servlets, JSP, MySQL, HTML, CSS, and JavaScript.

## Features

- User registration and login
- Admin dashboard and user management
- Travel applications and booking requests
- Blog posts, comments, likes, and ratings
- Contact and inquiry management
- Email notifications and password reset verification
- Profile management

## Technologies Used

- Java 11
- Java Servlets
- JavaServer Pages (JSP)
- MySQL
- Apache Tomcat 9
- Maven
- HikariCP
- BCrypt password hashing
- JavaMail API

## Requirements

Install the following software before running the project:

- JDK 11 or later
- Apache Tomcat 9
- MySQL Server
- MySQL Workbench (recommended)
- Apache Maven

## Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/Travel-Sri-Lanka-Servlet-JSP.git
```

Open the project in your preferred Java IDE.

### 2. Create the database

1. Start MySQL Server.
2. Open MySQL Workbench.
3. Open the SQL file located at:

   `DB/travel_sri_lanka_db.sql`

4. Execute the SQL script to create and populate the database.

The SQL file includes sample users, blog posts, applications, comments, likes, ratings, and contact messages.

### 3. Configure the database connection

Open:

`src/main/java/com/travelsrilanka/util/DatabaseUtil.java`

Replace the database username and password placeholders with your own MySQL credentials:

```java
// Database username: Replace with your own MySQL username.
config.setUsername("YOUR_DATABASE_USERNAME");

// Database password: Replace with your own MySQL password.
config.setPassword("YOUR_DATABASE_PASSWORD");
```

Also check the database username and password placeholders in:

`src/main/webapp/WEB-INF/web.xml`

Replace them with your own values.

### 4. Configure email settings (optional)

The project contains email configuration in:

- `src/main/java/com/travelsrilanka/util/EmailUtil.java`
- `src/main/java/com/travelsrilanka/service/EmailService.java`

Replace the email address and Gmail App Password placeholders with your own email credentials.

For Gmail, use a Gmail App Password rather than your normal Google account password. Email functionality requires valid SMTP credentials.

### 5. Build the project

Open a terminal in the project root and run:

```bash
mvn clean package
```

Maven will generate the WAR file inside the `target` directory.

### 6. Run the application

Deploy the generated WAR file to Apache Tomcat 9.

The Maven configuration uses the application context path:

`/travel-sri-lanka-professional`

Open the application in your browser:

`http://localhost:8080/travel-sri-lanka-professional/`

The actual port depends on your Tomcat configuration.

## Demo Login Accounts

The SQL script inserts demonstration accounts for testing.

### Administrator Accounts

| Role | Email | Password |
|---|---|---|
| Super Admin | admin@travelsrilanka.com | admin123 |
| Content Manager | content@travelsrilanka.com | admin123 |
| Support Admin | support@travelsrilanka.com | admin123 |

### Regular User Accounts

| Email | Password |
|---|---|
| john@example.com | admin123 |
| sarah@example.com | admin123 |
| mike@example.com | admin123 |

**Important:** These are demonstration accounts included in the sample database. They are not intended for production use. Change or replace the demo credentials before deploying a real application.

## Project Structure

```text
Travel-Sri-Lanka-Servlet-JSP/
│
├── DB/
│   └── travel_sri_lanka_db.sql
│
├── src/
│   └── main/
│       ├── java/
│       │   └── com/travelsrilanka/
│       │       ├── controller/
│       │       ├── dao/
│       │       ├── model/
│       │       ├── service/
│       │       └── util/
│       │
│       └── webapp/
│           └── WEB-INF/
│
├── pom.xml
├── .gitignore
└── README.md
```

## Notes

- The project is configured for Apache Tomcat 9.
- Database and email credentials must be configured locally.
- The `target/` directory contains generated build files and should not be committed to the repository.
- The SQL file contains sample data for demonstration and testing purposes.

## Author

Developed as a Java Servlet and JSP web application project.