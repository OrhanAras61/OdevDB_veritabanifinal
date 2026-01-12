USE OdevDB;
GO

CREATE TABLE Students (
    studentId INT IDENTITY PRIMARY KEY,
    fullName NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) UNIQUE NOT NULL,
    createdAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Courses (
    courseId INT IDENTITY PRIMARY KEY,
    courseName NVARCHAR(100) NOT NULL
);

CREATE TABLE Enrollments (
    enrollmentId INT IDENTITY PRIMARY KEY,
    studentId INT NOT NULL,
    courseId INT NOT NULL,
    enrollDate DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Enrollments_Student
        FOREIGN KEY (studentId) REFERENCES Students(studentId),
    CONSTRAINT FK_Enrollments_Course
        FOREIGN KEY (courseId) REFERENCES Courses(courseId)
);

CREATE TABLE StudentLog (
    logId INT IDENTITY PRIMARY KEY,
    studentId INT NOT NULL,
    action NVARCHAR(200),
    logDate DATETIME DEFAULT GETDATE()
);
GO

CREATE TRIGGER trg_LogStudentInsert
ON Students
AFTER INSERT
AS
BEGIN
    INSERT INTO StudentLog (studentId, action)
    SELECT studentId, 'Öðrenci sisteme eklendi'
    FROM inserted;
END;
GO

CREATE PROCEDURE sp_AddCourse
    @courseName NVARCHAR(100)
AS
BEGIN
    INSERT INTO Courses (courseName)
    VALUES (@courseName);
END;
GO
