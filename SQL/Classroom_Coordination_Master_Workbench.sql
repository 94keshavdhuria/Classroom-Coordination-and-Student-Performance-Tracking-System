-- ============================================================================
-- CLASSROOM COORDINATION & STUDENT PERFORMANCE TRACKING SYSTEM
-- Consolidated Master Workbench Script (Phases 1–4 Complete)
-- Author: Keshav Dhuria | Roll No.: 2510993580 | Section: G-16
-- Target RDBMS: MySQL 8.0.16+ (InnoDB Storage Engine) / MySQL Workbench
-- ============================================================================

-- ============================================================================
-- PART 1: DATABASE INITIALIZATION & 15+1 BCNF SCHEMA (DDL + INDEXES)
-- ============================================================================

DROP DATABASE IF EXISTS Classroom_Coordination_DB;
CREATE DATABASE Classroom_Coordination_DB
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE Classroom_Coordination_DB;

CREATE TABLE Department (
    Department_ID    INT          PRIMARY KEY AUTO_INCREMENT,
    Department_Name  VARCHAR(100) NOT NULL UNIQUE,
    Department_Code  VARCHAR(20)  NOT NULL UNIQUE,
    Office_Location  VARCHAR(100) NOT NULL,
    Contact_Email    VARCHAR(150) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Student (
    Student_ID       INT          PRIMARY KEY AUTO_INCREMENT,
    First_Name       VARCHAR(50)  NOT NULL,
    Last_Name        VARCHAR(50)  NOT NULL,
    Email            VARCHAR(150) NOT NULL UNIQUE,
    Date_of_Birth    DATE         NOT NULL,
    Admission_Date   DATE         NOT NULL,
    Semester         INT          NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    Section          VARCHAR(10)  NOT NULL,
    Student_Status   ENUM('Active', 'Graduated', 'Suspended', 'Withdrawn') NOT NULL DEFAULT 'Active',
    Department_ID    INT          NOT NULL,
    CONSTRAINT fk_student_dept FOREIGN KEY (Department_ID)
        REFERENCES Department(Department_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Student_Phone (
    Student_ID       INT          NOT NULL,
    Phone            VARCHAR(15)  NOT NULL,
    PRIMARY KEY (Student_ID, Phone),
    CONSTRAINT fk_phone_student FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Faculty (
    Faculty_ID       INT          PRIMARY KEY AUTO_INCREMENT,
    First_Name       VARCHAR(50)  NOT NULL,
    Last_Name        VARCHAR(50)  NOT NULL,
    Email            VARCHAR(150) NOT NULL UNIQUE,
    Phone            VARCHAR(15)  NOT NULL UNIQUE,
    Designation      VARCHAR(60)  NOT NULL,
    Joining_Date     DATE         NOT NULL,
    Specialization   VARCHAR(100) NOT NULL,
    Faculty_Status   ENUM('Active', 'On_Leave', 'Retired', 'Inactive') NOT NULL DEFAULT 'Active',
    Department_ID    INT          NOT NULL,
    CONSTRAINT fk_faculty_dept FOREIGN KEY (Department_ID)
        REFERENCES Department(Department_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Course (
    Course_ID        INT          PRIMARY KEY AUTO_INCREMENT,
    Course_Code      VARCHAR(20)  NOT NULL UNIQUE,
    Course_Name      VARCHAR(100) NOT NULL,
    Credits          INT          NOT NULL CHECK (Credits > 0),
    Semester         INT          NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    Course_Type      VARCHAR(30)  NOT NULL,
    Course_Status    ENUM('Active', 'Inactive', 'Completed') NOT NULL DEFAULT 'Active',
    Department_ID    INT          NOT NULL,
    CONSTRAINT fk_course_dept FOREIGN KEY (Department_ID)
        REFERENCES Department(Department_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Classroom (
    Classroom_ID     INT          PRIMARY KEY AUTO_INCREMENT,
    Room_Number      VARCHAR(20)  NOT NULL,
    Building_Name    VARCHAR(80)  NOT NULL,
    Floor_Number     INT          NOT NULL,
    Capacity         INT          NOT NULL CHECK (Capacity > 0),
    Room_Type        VARCHAR(30)  NOT NULL,
    Room_Status      ENUM('Available', 'Occupied', 'Maintenance', 'Inactive') NOT NULL DEFAULT 'Available',
    CONSTRAINT uq_building_room UNIQUE (Building_Name, Room_Number)
) ENGINE=InnoDB;

CREATE TABLE Enrollment (
    Enrollment_ID     INT         PRIMARY KEY AUTO_INCREMENT,
    Student_ID        INT         NOT NULL,
    Course_ID         INT         NOT NULL,
    Enrollment_Date   DATE        NOT NULL,
    Term_Semester     INT         NOT NULL CHECK (Term_Semester BETWEEN 1 AND 8),
    Academic_Year     VARCHAR(10) NOT NULL,
    Enrollment_Status ENUM('Enrolled', 'Active', 'Completed', 'Dropped', 'Cancelled') NOT NULL DEFAULT 'Enrolled',
    CONSTRAINT uq_student_course_term UNIQUE (Student_ID, Course_ID, Term_Semester, Academic_Year),
    CONSTRAINT fk_enroll_student FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_enroll_course FOREIGN KEY (Course_ID)
        REFERENCES Course(Course_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Faculty_Course (
    Faculty_ID       INT          NOT NULL,
    Course_ID        INT          NOT NULL,
    Academic_Year    VARCHAR(10)  NOT NULL,
    Semester         INT          NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    PRIMARY KEY (Faculty_ID, Course_ID, Academic_Year, Semester),
    CONSTRAINT fk_fc_faculty FOREIGN KEY (Faculty_ID)
        REFERENCES Faculty(Faculty_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_fc_course FOREIGN KEY (Course_ID)
        REFERENCES Course(Course_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Class_Schedule (
    Schedule_ID      INT          PRIMARY KEY AUTO_INCREMENT,
    Course_ID        INT          NOT NULL,
    Classroom_ID     INT          NOT NULL,
    Day              VARCHAR(10)  NOT NULL,
    Start_Time       TIME         NOT NULL,
    End_Time         TIME         NOT NULL,
    Class_Date       DATE         NOT NULL,
    Schedule_Status  ENUM('Scheduled', 'Completed', 'Cancelled', 'Postponed') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT chk_sched_time CHECK (End_Time > Start_Time),
    CONSTRAINT fk_sched_course FOREIGN KEY (Course_ID)
        REFERENCES Course(Course_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sched_room FOREIGN KEY (Classroom_ID)
        REFERENCES Classroom(Classroom_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Attendance (
    Attendance_ID     INT         PRIMARY KEY AUTO_INCREMENT,
    Student_ID        INT         NOT NULL,
    Schedule_ID       INT         NOT NULL,
    Attendance_Date   DATE        NOT NULL,
    Attendance_Status ENUM('Present', 'Absent', 'Late') NOT NULL,
    Recorded_Time     TIME,
    Remarks           VARCHAR(255),
    CONSTRAINT uq_student_schedule UNIQUE (Student_ID, Schedule_ID),
    CONSTRAINT fk_att_student FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_att_sched FOREIGN KEY (Schedule_ID)
        REFERENCES Class_Schedule(Schedule_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Assignment (
    Assignment_ID     INT           PRIMARY KEY AUTO_INCREMENT,
    Faculty_ID        INT           NOT NULL,
    Assignment_Title  VARCHAR(150)  NOT NULL,
    Description       TEXT,
    Assigned_Date     DATE          NOT NULL,
    Due_Date          DATE          NOT NULL,
    Maximum_Marks     DECIMAL(6, 2) NOT NULL CHECK (Maximum_Marks > 0),
    Assignment_Status ENUM('Draft', 'Published', 'Closed', 'Cancelled') NOT NULL DEFAULT 'Draft',
    CONSTRAINT chk_assign_dates CHECK (Due_Date >= Assigned_Date),
    CONSTRAINT fk_assign_faculty FOREIGN KEY (Faculty_ID)
        REFERENCES Faculty(Faculty_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Submission (
    Submission_ID     INT           PRIMARY KEY AUTO_INCREMENT,
    Assignment_ID     INT           NOT NULL,
    Student_ID        INT           NOT NULL,
    Submission_Date   DATE,
    Submission_Time   TIME,
    File_Reference    VARCHAR(255),
    Obtained_Marks    DECIMAL(6, 2) CHECK (Obtained_Marks IS NULL OR Obtained_Marks >= 0),
    Submission_Status ENUM('Submitted', 'Late', 'Not_Submitted', 'Resubmission') NOT NULL DEFAULT 'Submitted',
    Faculty_Remarks   VARCHAR(255),
    CONSTRAINT uq_assign_student UNIQUE (Assignment_ID, Student_ID),
    CONSTRAINT fk_sub_assign FOREIGN KEY (Assignment_ID)
        REFERENCES Assignment(Assignment_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_sub_student FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Examination (
    Exam_ID           INT           PRIMARY KEY AUTO_INCREMENT,
    Course_ID         INT           NOT NULL,
    Exam_Name         VARCHAR(100)  NOT NULL,
    Exam_Date         DATE          NOT NULL,
    Start_Time        TIME          NOT NULL,
    End_Time          TIME          NOT NULL,
    Maximum_Marks     DECIMAL(6, 2) NOT NULL CHECK (Maximum_Marks > 0),
    Exam_Type         VARCHAR(30)   NOT NULL,
    Exam_Status       ENUM('Scheduled', 'Completed', 'Cancelled', 'Postponed') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT chk_exam_time CHECK (End_Time > Start_Time),
    CONSTRAINT fk_exam_course FOREIGN KEY (Course_ID)
        REFERENCES Course(Course_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Result (
    Result_ID         INT           PRIMARY KEY AUTO_INCREMENT,
    Student_ID        INT           NOT NULL,
    Exam_ID           INT           NOT NULL,
    Marks_Obtained    DECIMAL(6, 2) NOT NULL CHECK (Marks_Obtained >= 0),
    Grade             VARCHAR(5),
    Result_Status     ENUM('Pending', 'Published', 'Withheld') NOT NULL DEFAULT 'Pending',
    Published_Date    DATE,
    CONSTRAINT uq_student_exam UNIQUE (Student_ID, Exam_ID),
    CONSTRAINT fk_res_student FOREIGN KEY (Student_ID)
        REFERENCES Student(Student_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_res_exam FOREIGN KEY (Exam_ID)
        REFERENCES Examination(Exam_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Learning_Resource (
    Resource_ID       INT          PRIMARY KEY AUTO_INCREMENT,
    Faculty_ID        INT          NOT NULL,
    Course_ID         INT          NOT NULL,
    Resource_Title    VARCHAR(150) NOT NULL,
    Resource_Type     VARCHAR(40)  NOT NULL,
    Upload_Date       DATE         NOT NULL,
    Resource_Link     VARCHAR(255) NOT NULL,
    Resource_Status   ENUM('Available', 'Archived', 'Removed') NOT NULL DEFAULT 'Available',
    CONSTRAINT fk_resrc_faculty FOREIGN KEY (Faculty_ID)
        REFERENCES Faculty(Faculty_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_resrc_course FOREIGN KEY (Course_ID)
        REFERENCES Course(Course_ID) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Result_Audit_Log (
    Audit_ID          INT           PRIMARY KEY AUTO_INCREMENT,
    Result_ID         INT           NOT NULL,
    Old_Marks         DECIMAL(6, 2) NOT NULL,
    New_Marks         DECIMAL(6, 2) NOT NULL,
    Old_Grade         VARCHAR(5)    NOT NULL,
    New_Grade         VARCHAR(5)    NOT NULL,
    Changed_At        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE INDEX idx_enroll_course_status ON Enrollment (Course_ID, Enrollment_Status);
CREATE INDEX idx_sched_course_date    ON Class_Schedule (Course_ID, Class_Date);
CREATE INDEX idx_result_exam_status   ON Result (Exam_ID, Result_Status);

-- ============================================================================
-- PART 2: SEED DATA
-- ============================================================================

INSERT INTO Department (Department_ID, Department_Name, Department_Code, Office_Location, Contact_Email) VALUES
(1, 'Computer Science and Engineering', 'CSE', 'Academic Block A', 'cse@university.edu'),
(2, 'Mathematics',                      'MA',  'Academic Block B', 'math@university.edu');

INSERT INTO Student (Student_ID, First_Name, Last_Name, Email, Date_of_Birth, Admission_Date, Semester, Section, Student_Status, Department_ID) VALUES
(1, 'Keshav', 'Dhuria', 'keshav.2510993580@university.edu', '2006-05-14', '2025-08-01', 3, 'G-16', 'Active', 1),
(2, 'Ananya', 'Sharma', 'ananya.sharma@university.edu',     '2006-08-22', '2025-08-01', 3, 'G-16', 'Active', 1),
(3, 'Rohan',  'Verma',  'rohan.verma@university.edu',       '2006-11-03', '2025-08-01', 3, 'G-16', 'Active', 1);

INSERT INTO Student_Phone (Student_ID, Phone) VALUES
(1, '9876500101'),
(1, '9876500199'),
(2, '9876500102'),
(3, '9876500103');

INSERT INTO Faculty (Faculty_ID, First_Name, Last_Name, Email, Phone, Designation, Joining_Date, Specialization, Faculty_Status, Department_ID) VALUES
(1, 'Neha',   'Kapoor', 'neha.kapoor@university.edu',  '9876500201', 'Assistant Professor', '2021-07-15', 'Database Management Systems', 'Active', 1),
(2, 'Rajesh', 'Mehta',  'rajesh.mehta@university.edu', '9876500202', 'Associate Professor', '2019-06-10', 'Applied Mathematics',         'Active', 2);

INSERT INTO Course (Course_ID, Course_Code, Course_Name, Credits, Semester, Course_Type, Course_Status, Department_ID) VALUES
(1, 'CS301', 'Database Management Systems', 4, 3, 'Core', 'Active', 1),
(2, 'CS302', 'Operating Systems',           4, 3, 'Core', 'Active', 1),
(3, 'MA301', 'Discrete Mathematics',        3, 3, 'Core', 'Active', 2);

INSERT INTO Classroom (Classroom_ID, Room_Number, Building_Name, Floor_Number, Capacity, Room_Type, Room_Status) VALUES
(1, 'A-204', 'Academic Block A', 2, 60, 'Lecture Hall',  'Available'),
(2, 'B-102', 'Academic Block B', 1, 45, 'Tutorial Room', 'Available');

INSERT INTO Enrollment (Enrollment_ID, Student_ID, Course_ID, Enrollment_Date, Term_Semester, Academic_Year, Enrollment_Status) VALUES
(1, 1, 1, '2026-08-01', 3, '2026-27', 'Enrolled'),
(2, 1, 2, '2026-08-01', 3, '2026-27', 'Enrolled'),
(3, 2, 1, '2026-08-01', 3, '2026-27', 'Enrolled'),
(4, 3, 3, '2026-08-01', 3, '2026-27', 'Enrolled');

INSERT INTO Faculty_Course (Faculty_ID, Course_ID, Academic_Year, Semester) VALUES
(1, 1, '2026-27', 3),
(1, 2, '2026-27', 3),
(2, 3, '2026-27', 3);

INSERT INTO Class_Schedule (Schedule_ID, Course_ID, Classroom_ID, Day, Start_Time, End_Time, Class_Date, Schedule_Status) VALUES
(1, 1, 1, 'Monday',    '09:00:00', '10:00:00', '2026-10-12', 'Completed'),
(2, 1, 1, 'Wednesday', '09:00:00', '10:00:00', '2026-10-14', 'Completed'),
(3, 2, 1, 'Thursday',  '10:15:00', '11:15:00', '2026-10-15', 'Scheduled');

INSERT INTO Attendance (Attendance_ID, Student_ID, Schedule_ID, Attendance_Date, Attendance_Status, Recorded_Time, Remarks) VALUES
(1, 1, 1, '2026-10-12', 'Present', '09:02:00', 'On time'),
(2, 2, 1, '2026-10-12', 'Present', '09:03:00', 'On time'),
(3, 2, 2, '2026-10-14', 'Absent',  '09:05:00', 'Unexcused absence');

INSERT INTO Assignment (Assignment_ID, Faculty_ID, Assignment_Title, Description, Assigned_Date, Due_Date, Maximum_Marks, Assignment_Status) VALUES
(1, 1, 'Normalization Worksheet', 'FD and BCNF normal-form decomposition practice', '2026-11-01', '2026-11-25', 20.00, 'Published');

INSERT INTO Submission (Submission_ID, Assignment_ID, Student_ID, Submission_Date, Submission_Time, File_Reference, Obtained_Marks, Submission_Status, Faculty_Remarks) VALUES
(1, 1, 1, '2026-11-20', '18:20:00', 'files/keshav_norm.pdf', 18.00, 'Submitted', 'Good work'),
(2, 1, 2, '2026-11-21', '17:10:00', 'files/ananya_norm.pdf', 16.50, 'Submitted', 'Revise key analysis');

INSERT INTO Examination (Exam_ID, Course_ID, Exam_Name, Exam_Date, Start_Time, End_Time, Maximum_Marks, Exam_Type, Exam_Status) VALUES
(1, 1, 'DBMS Midterm', '2026-11-15', '10:00:00', '11:30:00', 50.00, 'Midterm', 'Completed');

INSERT INTO Result (Result_ID, Student_ID, Exam_ID, Marks_Obtained, Grade, Result_Status, Published_Date) VALUES
(1, 1, 1, 46.50, NULL, 'Pending', '2026-11-18'),
(2, 2, 1, 41.00, NULL, 'Pending', '2026-11-18');

INSERT INTO Learning_Resource (Resource_ID, Faculty_ID, Course_ID, Resource_Title, Resource_Type, Upload_Date, Resource_Link, Resource_Status) VALUES
(1, 1, 1, 'Normalization Notes',       'PDF', '2026-11-05', 'https://example.edu/dbms/normalization.pdf', 'Available'),
(2, 1, 2, 'Process Scheduling Slides', 'PPT', '2026-11-06', 'https://example.edu/os/scheduling.pptx',    'Available');

-- ============================================================================
-- PART 3: PHASE 4 STORED PROGRAMS (CURSORS, PROCEDURES, FUNCTIONS, TRIGGERS)
-- ============================================================================

-- Cursor 1: Low-Attendance Student Alert Generator
DELIMITER //
CREATE PROCEDURE sp_GenerateLowAttendanceAlerts( IN p_Min_Threshold DECIMAL(5, 2) )
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Student_ID INT;
    DECLARE v_Student_Name VARCHAR(105);
    DECLARE v_Course_Code VARCHAR(20);
    DECLARE v_Total_Classes INT;
    DECLARE v_Present_Classes INT;
    DECLARE v_Pct DECIMAL(5, 2);

    DECLARE cur_Attendance CURSOR FOR
        SELECT
            s.Student_ID,
            CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
            c.Course_Code,
            COUNT(a.Attendance_ID) AS Total_Classes,
            SUM(CASE WHEN a.Attendance_Status IN ('Present', 'Late') THEN 1 ELSE 0 END) AS Present_Classes
        FROM Enrollment e
        INNER JOIN Student s ON e.Student_ID = s.Student_ID
        INNER JOIN Course c ON e.Course_ID = c.Course_ID
        LEFT JOIN Class_Schedule cs ON c.Course_ID = cs.Course_ID
        LEFT JOIN Attendance a ON s.Student_ID = a.Student_ID AND cs.Schedule_ID = a.Schedule_ID
        WHERE e.Enrollment_Status = 'Enrolled'
        GROUP BY s.Student_ID, Student_Name, c.Course_Code;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS Temp_Attendance_Alerts;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cursor Execution Error: Failed while generating attendance alerts.';
    END;

    DROP TEMPORARY TABLE IF EXISTS Temp_Attendance_Alerts;
    CREATE TEMPORARY TABLE Temp_Attendance_Alerts (
        Student_ID INT,
        Student_Name VARCHAR(105),
        Course_Code VARCHAR(20),
        Attendance_Pct DECIMAL(5, 2),
        Alert_Message VARCHAR(60)
    );

    OPEN cur_Attendance;
    read_loop: LOOP
        FETCH cur_Attendance INTO v_Student_ID, v_Student_Name, v_Course_Code, v_Total_Classes, v_Present_Classes;
        IF v_Done = 1 THEN LEAVE read_loop; END IF;

        IF v_Total_Classes > 0 THEN
            SET v_Pct = ROUND((v_Present_Classes / v_Total_Classes) * 100, 2);
            IF v_Pct < p_Min_Threshold THEN
                INSERT INTO Temp_Attendance_Alerts
                VALUES (v_Student_ID, v_Student_Name, v_Course_Code, v_Pct, CONCAT('LOW ATTENDANCE (<', FLOOR(p_Min_Threshold), ')'));
            END IF;
        END IF;
    END LOOP;
    CLOSE cur_Attendance;

    SELECT * FROM Temp_Attendance_Alerts ORDER BY Attendance_Pct ASC;
    DROP TEMPORARY TABLE IF EXISTS Temp_Attendance_Alerts;
END //
DELIMITER ;

-- Cursor 2: Batch Examination Letter-Grade Processor
DELIMITER //
CREATE PROCEDURE sp_BatchCalculateExamGrades( IN p_Exam_ID INT, OUT p_Processed_Count INT )
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Result_ID INT;
    DECLARE v_Marks DECIMAL(6, 2);
    DECLARE v_Max_Marks DECIMAL(6, 2);
    DECLARE v_Pct DECIMAL(5, 2);
    DECLARE v_New_Grade VARCHAR(5);

    DECLARE cur_Results CURSOR FOR
        SELECT r.Result_ID, r.Marks_Obtained, e.Maximum_Marks
        FROM Result r
        INNER JOIN Examination e ON r.Exam_ID = e.Exam_ID
        WHERE r.Exam_ID = p_Exam_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_Processed_Count = -1;
    END;

    SET p_Processed_Count = 0;
    START TRANSACTION;
    OPEN cur_Results;
    grade_loop: LOOP
        FETCH cur_Results INTO v_Result_ID, v_Marks, v_Max_Marks;
        IF v_Done = 1 THEN LEAVE grade_loop; END IF;

        SET v_Pct = (v_Marks / v_Max_Marks) * 100;
        IF v_Pct >= 90.00 THEN SET v_New_Grade = 'A+';
        ELSEIF v_Pct >= 80.00 THEN SET v_New_Grade = 'A';
        ELSEIF v_Pct >= 70.00 THEN SET v_New_Grade = 'B+';
        ELSEIF v_Pct >= 60.00 THEN SET v_New_Grade = 'B';
        ELSEIF v_Pct >= 50.00 THEN SET v_New_Grade = 'C';
        ELSE SET v_New_Grade = 'F';
        END IF;

        UPDATE Result
        SET Grade = v_New_Grade, Result_Status = 'Published'
        WHERE Result_ID = v_Result_ID;

        SET p_Processed_Count = p_Processed_Count + 1;
    END LOOP;
    CLOSE cur_Results;
    COMMIT;
END //
DELIMITER ;

-- Stored Procedure 1: Validated Student Course Enrollment
DELIMITER //
CREATE PROCEDURE sp_EnrollStudentInCourse(
    IN  p_Student_ID      INT,
    IN  p_Course_ID       INT,
    IN  p_Term_Semester   INT,
    IN  p_Academic_Year   VARCHAR(10),
    OUT p_Status_Message  VARCHAR(150)
)
BEGIN
    DECLARE v_Student_Status VARCHAR(20);
    DECLARE v_Course_Status  VARCHAR(20);

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_Status_Message = CONCAT('ERROR (1062): Duplicate enrollment for Student ', p_Student_ID, ' in Course ', p_Course_ID, '.');
    END;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        ROLLBACK;
        SET p_Status_Message = 'ERROR (1452): Invalid Student_ID or Course_ID reference.';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_Status_Message = 'ERROR: Unexpected database failure during enrollment.';
    END;

    START TRANSACTION;
    SELECT Student_Status INTO v_Student_Status FROM Student WHERE Student_ID = p_Student_ID;
    SELECT Course_Status  INTO v_Course_Status  FROM Course  WHERE Course_ID  = p_Course_ID;

    IF v_Student_Status IS NULL OR v_Course_Status IS NULL THEN
        ROLLBACK;
        SET p_Status_Message = 'FAILED: Student or Course record not found.';
    ELSEIF v_Student_Status <> 'Active' THEN
        ROLLBACK;
        SET p_Status_Message = CONCAT('FAILED: Student status is ', v_Student_Status, ' (must be Active).');
    ELSEIF v_Course_Status <> 'Active' THEN
        ROLLBACK;
        SET p_Status_Message = CONCAT('FAILED: Course status is ', v_Course_Status, ' (must be Active).');
    ELSE
        INSERT INTO Enrollment (Student_ID, Course_ID, Enrollment_Date, Term_Semester, Academic_Year, Enrollment_Status)
        VALUES (p_Student_ID, p_Course_ID, CURDATE(), p_Term_Semester, p_Academic_Year, 'Enrolled');
        COMMIT;
        SET p_Status_Message = CONCAT('SUCCESS: Student ', p_Student_ID, ' enrolled in Course ', p_Course_ID, ' (', p_Academic_Year, ')');
    END IF;
END //
DELIMITER ;

-- Stored Procedure 2: Bulk Class Session Attendance Recorder
DELIMITER //
CREATE PROCEDURE sp_RecordBulkAttendance(
    IN  p_Schedule_ID      INT,
    IN  p_Attendance_Date  DATE,
    IN  p_Default_Status   VARCHAR(10),
    OUT p_Records_Inserted INT
)
BEGIN
    DECLARE v_Course_ID INT;

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_Records_Inserted = -1;
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_Records_Inserted = -2;
    END;

    START TRANSACTION;
    SELECT Course_ID INTO v_Course_ID FROM Class_Schedule WHERE Schedule_ID = p_Schedule_ID;

    IF v_Course_ID IS NULL THEN
        ROLLBACK;
        SET p_Records_Inserted = 0;
    ELSE
        INSERT INTO Attendance (Student_ID, Schedule_ID, Attendance_Date, Attendance_Status, Recorded_Time, Remarks)
        SELECT e.Student_ID, p_Schedule_ID, p_Attendance_Date, p_Default_Status, CURTIME(), 'Bulk class attendance'
        FROM Enrollment e
        WHERE e.Course_ID = v_Course_ID AND e.Enrollment_Status = 'Enrolled';

        SET p_Records_Inserted = ROW_COUNT();
        COMMIT;
    END IF;
END //
DELIMITER ;

-- Function 1: Student Course Attendance Percentage Calculator
DELIMITER //
CREATE FUNCTION fn_GetStudentAttendancePct( p_Student_ID INT, p_Course_ID INT )
RETURNS DECIMAL(5, 2)
READS SQL DATA
BEGIN
    DECLARE v_Total INT DEFAULT 0;
    DECLARE v_Attended INT DEFAULT 0;

    SELECT
        COUNT(a.Attendance_ID),
        COALESCE(SUM(CASE WHEN a.Attendance_Status IN ('Present', 'Late') THEN 1 ELSE 0 END), 0)
    INTO v_Total, v_Attended
    FROM Attendance a
    INNER JOIN Class_Schedule cs ON a.Schedule_ID = cs.Schedule_ID
    WHERE a.Student_ID = p_Student_ID AND cs.Course_ID = p_Course_ID;

    IF v_Total = 0 THEN RETURN 0.00; END IF;
    RETURN ROUND((v_Attended / v_Total) * 100, 2);
END //
DELIMITER ;

-- Function 2: Standardized Examination Letter-Grade Evaluator
DELIMITER //
CREATE FUNCTION fn_ComputeLetterGrade( p_Marks_Obtained DECIMAL(6, 2), p_Max_Marks DECIMAL(6, 2) )
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    DECLARE v_Pct DECIMAL(5, 2);

    IF p_Max_Marks IS NULL OR p_Max_Marks <= 0
       OR p_Marks_Obtained IS NULL OR p_Marks_Obtained < 0 OR p_Marks_Obtained > p_Max_Marks THEN
        RETURN 'INVALID';
    END IF;

    SET v_Pct = (p_Marks_Obtained / p_Max_Marks) * 100;
    IF v_Pct >= 90.00 THEN RETURN 'A+';
    ELSEIF v_Pct >= 80.00 THEN RETURN 'A';
    ELSEIF v_Pct >= 70.00 THEN RETURN 'B+';
    ELSEIF v_Pct >= 60.00 THEN RETURN 'B';
    ELSEIF v_Pct >= 50.00 THEN RETURN 'C';
    ELSE RETURN 'F';
    END IF;
END //
DELIMITER ;

-- Trigger 1: Pre-Insert Examination Marks Range Validator
DELIMITER //
CREATE TRIGGER trg_ValidateExamMarks_BeforeInsert
BEFORE INSERT ON Result
FOR EACH ROW
BEGIN
    DECLARE v_Max_Marks DECIMAL(6, 2);

    SELECT Maximum_Marks INTO v_Max_Marks FROM Examination WHERE Exam_ID = NEW.Exam_ID;
    IF v_Max_Marks IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Failed: Referenced Exam_ID does not exist.';
    ELSEIF NEW.Marks_Obtained < 0 OR NEW.Marks_Obtained > v_Max_Marks THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Failed: Marks_Obtained cannot exceed Examination Maximum_Marks.';
    END IF;
END //
DELIMITER ;

-- Trigger 2: Post-Update Result & Grade Change Audit Logger
DELIMITER //
CREATE TRIGGER trg_AuditResultGrade_AfterUpdate
AFTER UPDATE ON Result
FOR EACH ROW
BEGIN
    IF OLD.Marks_Obtained <> NEW.Marks_Obtained OR OLD.Grade <> NEW.Grade THEN
        INSERT INTO Result_Audit_Log (Result_ID, Old_Marks, New_Marks, Old_Grade, New_Grade)
        VALUES (NEW.Result_ID, OLD.Marks_Obtained, NEW.Marks_Obtained, OLD.Grade, NEW.Grade);
    END IF;
END //
DELIMITER ;

-- ============================================================================
-- PART 4: EXECUTION TESTS, CATALOG CHECKS & ANALYTICAL QUERIES
-- ============================================================================

CALL sp_GenerateLowAttendanceAlerts(75.00);
CALL sp_GenerateLowAttendanceAlerts(100.00);

CALL sp_BatchCalculateExamGrades(1, @updated_count);
SELECT @updated_count AS Total_Records_Processed;
SELECT Result_ID, Exam_ID, Student_ID, Marks_Obtained, Grade, Result_Status FROM Result WHERE Exam_ID = 1;

CALL sp_EnrollStudentInCourse(2, 2, 3, '2026-27', @status_msg);
SELECT @status_msg AS Result_1;
CALL sp_EnrollStudentInCourse(2, 2, 3, '2026-27', @status_msg);
SELECT @status_msg AS Result_2;
CALL sp_EnrollStudentInCourse(999, 2, 3, '2026-27', @status_msg);
SELECT @status_msg AS Result_3;

CALL sp_RecordBulkAttendance(3, '2026-10-15', 'Present', @marked_rows);
SELECT @marked_rows AS Total_Students_Marked;
SELECT Attendance_ID, Student_ID, Schedule_ID, Attendance_Date, Attendance_Status FROM Attendance WHERE Schedule_ID = 3;
CALL sp_RecordBulkAttendance(3, '2026-10-15', 'Present', @marked_rows);
SELECT @marked_rows AS Duplicate_Check;

SELECT
    s.Student_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    c.Course_Code,
    fn_GetStudentAttendancePct(s.Student_ID, c.Course_ID) AS Attendance_Pct
FROM Student s
JOIN Enrollment e ON s.Student_ID = e.Student_ID
JOIN Course c ON e.Course_ID = c.Course_ID;

SELECT
    Result_ID, Student_ID, Marks_Obtained, 50.00 AS Max_Marks,
    fn_ComputeLetterGrade(Marks_Obtained, 50.00) AS Computed_Grade
FROM Result WHERE Exam_ID = 1;

SELECT
    fn_ComputeLetterGrade(62.00, 50.00) AS Over_Max,
    fn_ComputeLetterGrade(20.00, 0.00)  AS Zero_Max;

INSERT INTO Result (Exam_ID, Student_ID, Marks_Obtained, Grade, Result_Status, Published_Date)
VALUES (1, 3, 44.00, 'A', 'Published', '2026-12-09');

UPDATE Result SET Marks_Obtained = 45.50, Grade = 'A+' WHERE Result_ID = 2;
SELECT Audit_ID, Result_ID, Old_Marks, New_Marks, Old_Grade, New_Grade, Changed_At FROM Result_Audit_Log;

SELECT ROUTINE_NAME, ROUTINE_TYPE, DATA_TYPE AS RETURN_TYPE, IS_DETERMINISTIC
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = 'Classroom_Coordination_DB'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

SELECT TRIGGER_NAME, EVENT_MANIPULATION, ACTION_TIMING, EVENT_OBJECT_TABLE
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = 'Classroom_Coordination_DB';

-- Part V Query A: Comprehensive Student Academic Standing Dashboard
SELECT
    s.Student_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Full_Name,
    d.Department_Code,
    c.Course_Code,
    c.Course_Name,
    fn_GetStudentAttendancePct(s.Student_ID, c.Course_ID) AS Attendance_Pct,
    COALESCE(r.Marks_Obtained, 0.00) AS Exam_Marks,
    COALESCE(r.Grade, 'PENDING') AS Letter_Grade
FROM Student s
JOIN Department d ON s.Department_ID = d.Department_ID
JOIN Enrollment e ON s.Student_ID = e.Student_ID
JOIN Course c ON e.Course_ID = c.Course_ID
LEFT JOIN Examination ex ON c.Course_ID = ex.Course_ID
LEFT JOIN Result r ON s.Student_ID = r.Student_ID AND ex.Exam_ID = r.Exam_ID
WHERE s.Student_Status = 'Active'
ORDER BY s.Student_ID, c.Course_Code;

-- Part V Query B: Classroom Utilization & Capacity Compliance Audit
SELECT
    cl.Building_Name,
    cl.Room_Number,
    cl.Capacity AS Room_Capacity,
    c.Course_Code,
    cs.Day,
    cs.Start_Time,
    cs.End_Time,
    COUNT(e.Student_ID) AS Enrolled_Count,
    (cl.Capacity - COUNT(e.Student_ID)) AS Remaining_Seats
FROM Class_Schedule cs
JOIN Classroom cl ON cs.Classroom_ID = cl.Classroom_ID
JOIN Course c ON cs.Course_ID = c.Course_ID
LEFT JOIN Enrollment e ON c.Course_ID = e.Course_ID AND e.Enrollment_Status = 'Enrolled'
GROUP BY cs.Schedule_ID, cl.Building_Name, cl.Room_Number, cl.Capacity,
         c.Course_Code, cs.Day, cs.Start_Time, cs.End_Time
HAVING Enrolled_Count <= cl.Capacity;
