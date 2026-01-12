USE OdevDB;
GO

IF OBJECT_ID('Enrollments') IS NOT NULL DROP TABLE Enrollments;
IF OBJECT_ID('Courses') IS NOT NULL DROP TABLE Courses;
IF OBJECT_ID('Students') IS NOT NULL DROP TABLE Students;
IF OBJECT_ID('Instructors') IS NOT NULL DROP TABLE Instructors;
GO


CREATE TABLE Students (
    StudentID INT IDENTITY PRIMARY KEY,
    FullName NVARCHAR(100),
    Email NVARCHAR(100),
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Instructors (
    InstructorID INT IDENTITY PRIMARY KEY,
    FullName NVARCHAR(100),
    Department NVARCHAR(100)
);

CREATE TABLE Courses (
    CourseID INT IDENTITY PRIMARY KEY,
    CourseName NVARCHAR(100),
    InstructorID INT,
    FOREIGN KEY (InstructorID) REFERENCES Instructors(InstructorID)
);

CREATE TABLE Enrollments (
    EnrollmentID INT IDENTITY PRIMARY KEY,
    StudentID INT,
    CourseID INT,
    EnrollDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
);

GO

INSERT INTO Instructors (FullName, Department)
VALUES
('Dr. Ali Yýlmaz', 'Bilgisayar Mühendisliði'),
('Dr. Ayþe Kaya', 'Elektrik Elektronik'),
('Dr. Mehmet Demir', 'Yazýlým'),
('Dr. Elif Çetin', 'Veri Bilimi'),
('Dr. Can Aksoy', 'Yapay Zeka');

INSERT INTO Courses (CourseName, InstructorID)
SELECT 
    'Ders_' + CAST(number AS NVARCHAR),
    ((number - 1) % 5) + 1
FROM master..spt_values
WHERE type = 'P' AND number BETWEEN 1 AND 10;

DECLARE @i INT = 1;
WHILE @i <= 50
BEGIN
    INSERT INTO Students (FullName, Email)
    VALUES (
        'Ogrenci_' + CAST(@i AS NVARCHAR),
        'ogrenci' + CAST(@i AS NVARCHAR) + '@uni.edu'
    );
    SET @i += 1;
END

INSERT INTO Enrollments (StudentID, CourseID)
SELECT 
    s.StudentID,
    ((s.StudentID + v.number) % 10) + 1
FROM Students s
CROSS JOIN (SELECT number FROM master..spt_values WHERE type='P' AND number BETWEEN 1 AND 3) v;

GO

SELECT COUNT(*) AS StudentCount FROM Students;
SELECT COUNT(*) AS CourseCount FROM Courses;
SELECT COUNT(*) AS EnrollmentCount FROM Enrollments;
GO
