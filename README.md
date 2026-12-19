# Travel Sri Lanka – Java Servlet & JSP Web Application

A travel agency web application developed using Java Servlets, JSP, MySQL, HTML, CSS, and JavaScript.

This project demonstrates the development of a dynamic web application using Java Enterprise Web Technologies. It includes user authentication, administration features, travel applications, blog management, contact management, and email notifications.

The project is publicly shared to help students learn, explore, and understand Java Servlet and JSP web application development.

---

## Project Features

- User registration and login
- User profile management
- Admin dashboard and user management
- Travel applications and booking requests
- Blog post management
- Blog comments, likes, and ratings
- Contact and inquiry management
- Email notifications
- Password reset verification
- Image uploading and management
- Database integration using MySQL

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Java | Backend programming |
| Java Servlets | Request handling and application logic |
| JSP | Dynamic web pages |
| MySQL | Database management |
| HTML5 | Web page structure |
| CSS3 | Styling and layout |
| JavaScript | Frontend interactions |
| Apache Tomcat 9 | Web application server |
| Apache Maven | Dependency and build management |
| HikariCP | Database connection pooling |
| JavaMail API | Email functionality |
| BCrypt | Password hashing |

---

## Requirements

Install the following software before running the project:

- JDK 11 or later
- Apache Tomcat 9
- MySQL Server
- MySQL Workbench (recommended)
- Apache Maven
- IntelliJ IDEA, Eclipse, or another Java IDE

---

## Installation and Setup

### 1. Clone the Repository

Open a terminal and execute:

```bash
git clone https://github.com/abheethakumara98-del/Travel-Sri-Lanka-Servlet-JSP.git
```

Navigate to the project directory:

```bash
cd Travel-Sri-Lanka-Servlet-JSP
```

Open the project in your preferred Java IDE.

### 2. Create the Database

1. Start your MySQL Server.
2. Open MySQL Workbench.
3. Open the SQL file located at:

   `DB/travel_sri_lanka_db.sql`

4. Execute the SQL script.

The script creates and populates the database with demonstration data, including sample users, applications, blog posts, comments, likes, ratings, and contact messages.

### 3. Configure the Database Connection

Open the following file:

`src/main/java/com/travelsrilanka/util/DatabaseUtil.java`

Find the database username and password configuration and replace the placeholders with your own MySQL credentials:

```java
// Database username: Replace with your own MySQL username.
config.setUsername("YOUR_DATABASE_USERNAME");

// Database password: Replace with your own MySQL password.
config.setPassword("YOUR_DATABASE_PASSWORD");
```

Also check the database configuration in:

`src/main/webapp/WEB-INF/web.xml`

Replace the corresponding username and password placeholders with your own MySQL credentials.

**Important:** Do not publish your real database password or other private credentials.

### 4. Configure Email Settings (Optional)

The project contains email configuration in the following files:

- `src/main/java/com/travelsrilanka/util/EmailUtil.java`
- `src/main/java/com/travelsrilanka/service/EmailService.java`

Replace the email address and password placeholders with your own email credentials.

For Gmail, use a Gmail App Password instead of your normal Google account password.

Email functionality requires valid SMTP credentials. Without configuring these credentials, email-related features may not work.

### 5. Build the Project

Open a terminal in the project root directory and execute:

```bash
mvn clean package
```

Maven will download the required dependencies and generate the WAR file inside the `target` directory.

### 6. Run the Application

Deploy the generated WAR file to Apache Tomcat 9.

The application context path is:

`/travel-sri-lanka-professional`

Start the Tomcat server and open the following URL in your browser:

```text
http://localhost:8080/travel-sri-lanka-professional/
```

**Note:** The port number may be different depending on your Tomcat configuration.

---

## Demo Login Accounts

The SQL database includes demonstration accounts for testing the application.

These accounts are provided so students can explore the different user roles and application features.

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

**Important:**

- These are dummy demonstration accounts included in the SQL database.
- The credentials are intended for local testing and educational purposes.
- Do not use these passwords for real accounts or production deployments.
- Anyone using this project can access the demo credentials.

---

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
│       │   └── com/
│       │       └── travelsrilanka/
│       │           ├── controller/
│       │           ├── dao/
│       │           ├── model/
│       │           ├── service/
│       │           └── util/
│       │
│       └── webapp/
│           └── WEB-INF/
│
├── .gitignore
├── build.sh
├── pom.xml
└── README.md
```

---

## Educational Use and Contributions

This project is shared publicly to help students learn and understand Java Servlet and JSP web application development.

Students are welcome to:

- Explore and study the source code.
- Use the code as a learning reference for academic projects.
- Modify and improve the code for educational purposes.
- Learn from the project structure, database design, and implementation.
- Experiment with the application and develop additional features.

If you use or adapt this project, please consider giving credit by linking to this repository.

**Academic Integrity:**

This project is intended as a learning resource. Students should understand the code they use, make their own contributions, and follow their university's academic integrity requirements. Do not submit someone else's work as your own.

Suggestions, improvements, and contributions are welcome.

---

## Important Notes

- The project is configured for Apache Tomcat 9.
- Database credentials must be configured locally.
- Email credentials must be configured locally if email functionality is required.
- The `target/` directory contains generated build files and is not included in the repository. Maven recreates it during the build process.
- The SQL file contains demonstration data for testing.
- Change demonstration credentials and review application security before any real-world deployment.

---

## Author

Developed as a Java Servlet and JSP web application project.

---

**Thank you for visiting this repository!**

I hope this project helps other students learn, experiment, and develop their own Java web applications.