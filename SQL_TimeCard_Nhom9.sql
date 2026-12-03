USE master;
GO
-- Xóa database nếu đã tồn tại
IF DB_ID('TimeCard') IS NOT NULL
BEGIN
    ALTER DATABASE TimeCard SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE TimeCard;
END
GO

CREATE DATABASE TimeCard ON PRIMARY
(
    NAME = 'TimeCard_Data',
    FILENAME = 'D:\BaiNhom9\TimeCard.mdf',
    SIZE = 10MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 5MB
)
LOG ON
(
    NAME = 'TimeCard_Log',
    FILENAME = 'D:\BaiNhom9\TimeCard_log.ldf',
    SIZE = 5MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 1MB
);
GO

-- Sử dụng database
USE TimeCard;
GO

CREATE SCHEMA HR; -- Quan Ly Nhan Su (Employee, TimeCards, TimeCardHours);
CREATE SCHEMA Fin; --Tai Chinh (Payments, PaymentMethods, TimeCardEx, Expensecode, Wordcodes)
CREATE SCHEMA Cus; -- Khach Hang (Clients, Project)



-- Xóa các bảng nếu đã tồn tại
DROP TABLE IF EXISTS [Cus].[Clients];
DROP TABLE IF EXISTS [Cus].[Projects];
DROP TABLE IF EXISTS [Fin].[ExpenseCodes];
DROP TABLE IF EXISTS [Fin].[PaymentMethods];
DROP TABLE IF EXISTS [Fin].[Payments];
DROP TABLE IF EXISTS [Fin].[TimeCardExpenses];
DROP TABLE IF EXISTS [Fin].[WorkCodes];
DROP TABLE IF EXISTS [HR].[Employees];
DROP TABLE IF EXISTS [HR].[TimeCardHours];
DROP TABLE IF EXISTS [HR].[TimeCards];
GO

-- CLIENTS
CREATE TABLE Cus.Clients (
	ClientID INT identity(1,1) NOT NULL,
    CompanyName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(50) NOT NULL,
    Zip VARCHAR(20) NOT NULL,
    Country VARCHAR(50) NOT NULL,
    ContactPerson VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
	CONSTRAINT Check_Phone CHECK (Phone LIKE '[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]')
);

-- EMPLOYEES
CREATE TABLE HR.Employees (
	EmployeeID INT identity(1,1) NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50),
    Title VARCHAR(100) NOT NULL CHECK (Title IN ('Trainee', 'Team Member' , 'Team Leader',
	'Project Manager' , 'Senior Project Manager')),
    Phone VARCHAR(20) NOT NULL 
	CONSTRAINT CHECK_Phone1 CHECK (Phone LIKE '[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'),
    BillingRate DECIMAL(10,2) NOT NULL CHECK (BillingRate > 0),
);


-- PROJECTS
CREATE TABLE Cus.Projects (
	ProjectID INT identity(1,1) NOT NULL,
    ProjectName NVARCHAR(100) NOT NULL,
    ProjectDescription NVARCHAR(MAX),
    ClientID INT,
    BillingEstimate DECIMAL(12,2) NOT NULL CHECK (BillingEstimate > 1000),
    EmployeeID INT, 
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
	CONSTRAINT Check_EndDate_After_StartDate CHECK (EndDate > StartDate)
);

-- WORK CODES
CREATE TABLE Fin.WorkCodes (
	WorkCodeID INT identity(1,1) NOT NULL,
    Description NVARCHAR(200) NOT NULL,
);

-- EXPENSE CODES
CREATE TABLE Fin.ExpenseCodes (
	ExpenseCodeID INT identity(1,1) NOT NULL,
    Description NVARCHAR(200) NOT NULL
);


-- TIME CARDS
CREATE TABLE HR.TimeCards (
	TimeCardID INT identity(1,1) NOT NULL,
    EmployeeID INT NOT NULL,
    DateIssued DATE NOT NULL,
);

-- TIME CARD HOURS
CREATE TABLE HR.TimeCardHours (
	TimeCardDetailID INT identity(1,1) NOT NULL,
    TimeCardID INT NOT NULL,
    DateWorked DATE NOT NULL,
    ProjectID INT NOT NULL,
    WorkDescription VARCHAR(200) NOT NULL,
    BillableHours DECIMAL(5,2) NOT NULL CHECK (BillableHours >0),
    TotalCost DECIMAL(12,2) NOT NULL,
    WorkCodeID INT NOT NULL,
);

-- TIME CARD EXPENSES
CREATE TABLE Fin.TimeCardExpenses (
	TimeCardExpenseID INT identity(1,1) NOT NULL,
    TimeCardID INT NOT NULL,
    ExpenseDate DATE NOT NULL,
    ProjectID INT NOT NULL,
    ExpenseDescription NVARCHAR(200) NOT NULL,
    ExpenseAmount DECIMAL(12,2) NOT NULL CHECK (ExpenseAmount >0),
    ExpenseCodeID INT NOT NULL,
);

-- PAYMENT METHODS
CREATE TABLE Fin.PaymentMethods (
	PaymentMethodID INT identity(1,1) NOT NULL,
    Description NVARCHAR(100) NOT NULL
);

-- PAYMENTS
CREATE TABLE Fin.Payments (
	PaymentID INT identity(1,1) NOT NULL,
    ProjectID INT NOT NULL,
    PaymentAmount DECIMAL(12,2) NOT NULL CHECK (PaymentAmount >0),
    PaymentDate DATE NOT NULL,
    CreditCardNumber VARCHAR(20),
    CardHoldersName NVARCHAR(100),
    CreditCardExpiryDate DATE,
    PaymentMethodID INT NOT NULL,
	PaymentDue DECIMAL(12,2) NULL,
	CONSTRAINT Check_PaymentDue CHECK (PaymentDue IS NULL OR PaymentDue <= PaymentAmount),
);


-----Khoa Chinh

ALTER TABLE hr.employees
ADD CONSTRAINT pk_employees PRIMARY KEY (employeeid);

ALTER TABLE hr.timecards
ADD CONSTRAINT pk_timecards PRIMARY KEY (timecardid);

ALTER TABLE hr.timecardhours
ADD CONSTRAINT pk_timecardhours PRIMARY KEY (timecarddetailid);

ALTER TABLE cus.clients
ADD CONSTRAINT pk_clients PRIMARY KEY (clientid);

ALTER TABLE cus.projects
ADD CONSTRAINT pk_projects PRIMARY KEY (projectid);

ALTER TABLE fin.workcodes
ADD CONSTRAINT pk_workcodes PRIMARY KEY (workcodeid);

ALTER TABLE fin.expensecodes
ADD CONSTRAINT pk_expensecodes PRIMARY KEY (ExpenseCodeID);

ALTER TABLE fin.timecardexpenses
ADD CONSTRAINT pk_timecardexpenses PRIMARY KEY (timecardexpenseid);

ALTER TABLE fin.paymentmethods
ADD CONSTRAINT pk_paymentmethods PRIMARY KEY (paymentmethodid);

ALTER TABLE fin.payments
ADD CONSTRAINT pk_payments PRIMARY KEY (paymentid);

----Khoa Ngoai
--Project
ALTER TABLE cus.projects
ADD CONSTRAINT fk_projects_clients
FOREIGN KEY (clientid) REFERENCES cus.clients(clientid);

ALTER TABLE cus.projects
ADD CONSTRAINT fk_projects_employees
FOREIGN KEY (employeeid) REFERENCES hr.employees(employeeid);

--TimeCard
ALTER TABLE hr.timecards
ADD CONSTRAINT fk_timecards_employees
FOREIGN KEY (employeeid) REFERENCES hr.employees(employeeid);

--TimeCardHours
ALTER TABLE hr.timecardhours
ADD CONSTRAINT fk_timecardhours_timecards
FOREIGN KEY (timecardid) REFERENCES hr.timecards(timecardid);

ALTER TABLE hr.timecardhours
ADD CONSTRAINT fk_timecardhours_projects
FOREIGN KEY (projectid) REFERENCES cus.projects(projectid);

ALTER TABLE hr.timecardhours
ADD CONSTRAINT fk_timecardhours_workcodes
FOREIGN KEY (workcodeid) REFERENCES fin.workcodes(workcodeid);

--TimeCardExpense
ALTER TABLE fin.timecardexpenses
ADD CONSTRAINT fk_expenses_timecards
FOREIGN KEY (timecardid) REFERENCES hr.timecards(timecardid);

ALTER TABLE fin.timecardexpenses
ADD CONSTRAINT fk_expenses_projects
FOREIGN KEY (projectid) REFERENCES cus.projects(projectid);	

ALTER TABLE fin.timecardexpenses
ADD CONSTRAINT fk_expenses_expensecodes
FOREIGN KEY (expensecodeid) REFERENCES fin.expensecodes(expensecodeid);

--PAYMENTS
ALTER TABLE fin.payments
ADD CONSTRAINT fk_payments_projects
FOREIGN KEY (projectid) REFERENCES cus.projects(projectid);

ALTER TABLE fin.payments
ADD CONSTRAINT fk_payments_paymentmethods
FOREIGN KEY (paymentmethodid) REFERENCES fin.paymentmethods(paymentmethodid);


INSERT INTO [Cus].[Clients] (CompanyName, Address, City, State, Zip, Country, ContactPerson, Phone)
VALUES
('Tech Solutions Ltd', '123 Elm Street', 'New York', 'NY', '10001', 'USA', 'John Doe', '123-4567'),
('Green Innovations', '456 Maple Ave', 'San Francisco', 'CA', '94101', 'USA', 'Jane Smith', '234-7890'),
('Harry Maguirt', '778 NewTons', 'Georgia', 'GR', '22356', 'USA', 'Tony Belth', '345-6789'),
('Erlyn Mount', '512 Yolan', 'Maryland', 'ML', '57913', 'USA', 'Harry Kane', '456-1122'),
('Marhug Daemon', '204 Bonch', 'Virginia', 'VG', '22489', 'USA', 'Gate Belth', '567-3344');


INSERT INTO [HR].[Employees] (FirstName, LastName, Title, Phone, BillingRate)
VALUES
('Alice', 'Nguyen', 'Project Manager', '555-1111', 75.00),
('Bob', 'Tran', 'Team Member', '555-2222', 50.00),
('Carol', 'Le', 'Team Member', '555-3333', 60.00),
('David', 'Pham', 'Team Member', '555-4444', 55.00),
('Emma', 'Hoang', 'Team Member', '555-5555', 65.00);


INSERT INTO Cus.Projects (ProjectName, ProjectDescription, ClientID, BillingEstimate, EmployeeID, StartDate, EndDate)
VALUES
('Website Redesign', 'Redesign the corporate website', 1, 15000.00, 1, '2025-05-01', '2025-06-30'),
('Mobile App Development', 'Create a new Android/iOS app', 2, 30000.00, 2, '2025-04-15', '2025-07-15'),
('E-commerce Platform', 'Develop a full-featured e-commerce system', 3, 45000.00, 3, '2025-06-01', '2025-09-30'),
('CRM Integration', 'Integrate CRM with internal tools', 4, 20000.00, 4, '2025-05-20', '2025-07-10'),
('Data Migration', 'Migrate legacy data to new system', 5, 18000.00, 5, '2025-06-10', '2025-08-01');


INSERT INTO [Fin].[WorkCodes] (Description)
VALUES
('Development'),
('Design'),
('Testing'),
('Project Management'),
('Client Communication');


INSERT INTO [Fin].[ExpenseCodes] (Description)
VALUES
('Travel'),
('Software Licenses'),
('Testing'),
('Project Management'),
('Client Communication');

INSERT INTO [HR].[TimeCards] (EmployeeID, DateIssued)
VALUES
(1, '2025-06-01'),
(2, '2025-06-01'),
(3, '2025-06-01'),
(4, '2025-06-01'),
(5, '2025-06-01');

select * from [HR].[TimeCardHours]
INSERT INTO [HR].[TimeCardHours] (TimeCardID, DateWorked, ProjectID, WorkDescription, BillableHours, TotalCost, WorkCodeID)
VALUES
(1, '2025-06-02', 1, 'Homepage redesign', 6.0, 450.00, 1),
(2, '2025-06-03', 2, 'Login feature coding', 8.0, 400.00, 2),
(3, '2025-06-04', 3, 'Product catalog design', 5.0, 300.00, 3),
(4, '2025-06-05', 4, 'Client meeting and planning', 4.0, 220.00, 4),
(5, '2025-06-06', 5, 'Data mapping and transformation', 7.0, 455.00, 5);


INSERT INTO [Fin].[PaymentMethods] (Description)
VALUES
('Credit Card'),
('Bank Transfer'),
('Cash'),
('PayPal'),
('Check');

select*from [Fin].[Payments]
INSERT INTO [Fin].[Payments](ProjectID, PaymentAmount, PaymentDate, CreditCardNumber, CardHoldersName, CreditCardExpiryDate, PaymentMethodID, PaymentDue)
VALUES
(1, 5000.00, '2025-06-05', '4111111111111111', 'John Doe', '2026-01-31', 1, 4500.00),
(2, 10000.00, '2025-06-07', '5500000000000004', 'Jane Smith', '2027-12-31', 2, 9800.00),
(3, 15000.00, '2025-06-08', '340000000000009', 'Alice Le', '2026-09-30', 3, 14900.00),
(4, 8000.00, '2025-06-09', '6011000000000004', 'David Pham', '2025-11-30', 4, 7900.00),
(5, 9000.00, '2025-06-10', '4111111111111111', 'Emma Hoang', '2026-05-31', 5, 8500.00);




INSERT INTO [Fin].[TimeCardExpenses] (TimeCardID, ExpenseDate, ProjectID, ExpenseDescription, ExpenseAmount, ExpenseCodeID)
VALUES 
(1, '2025-06-10', 1, 'Travel to client site', 150.00, 1),
(2, '2025-06-12', 2, 'Purchase software', 300.00, 2),
(3, '2025-06-11', 3, 'Hotel for cloud workshop', 200.00, 3),
(4, '2025-06-13', 4, 'Consultant fee', 500.00, 4),
(5, '2025-06-16', 5, 'Team lunch with client', 120.00, 5);

select * from [Cus].[Clients];
select * from [Cus].[Projects];
select * from [Fin].[ExpenseCodes];
select * from [Fin].[PaymentMethods];
select * from [Fin].[Payments];
select * from [Fin].[TimeCardExpenses];
select * from [Fin].[WorkCodes];
select * from [HR].[Employees];
select * from [HR].[TimeCardHours];
select * from [HR].[TimeCards];



--------------------------------------------------------------
-- CÂU 1: Dự án đã có thanh toán, kèm thông tin khách hàng và người phụ trách
-- - Liệt kê các dự án đã có thanh toán
-- - Kèm thông tin khách hàng (CompanyName)
-- - Người phụ trách dự án (FirstName + LastName)
-- - Số tiền thanh toán (PaymentAmount)
-- - Điều kiện lọc:
--    + PaymentAmount > 0
--    + BillingRate >= 50
--------------------------------------------------------------
SELECT 
    p.projectid,
    p.projectname,
    c.companyname,
    e.firstname + ' ' + e.lastname AS managername,
    SUM(pay.paymentamount) AS totalpayment
FROM 
    cus.projects p
    INNER JOIN cus.clients c ON p.clientid = c.clientid
    INNER JOIN hr.employees e ON p.employeeid = e.employeeid
    INNER JOIN fin.payments pay ON p.projectid = pay.projectid
WHERE 
    pay.paymentamount > 0
    AND e.billingrate >= 50
GROUP BY 
	p.projectid, p.projectname, c.companyname, e.firstname, e.lastname;
-------------------------------------------------
CREATE PROCEDURE TEST_2 @projectid int 
AS
SELECT 
    p.projectid,
    p.projectname,
SUM (
    pay.paymentamount)
FROM 
    cus.projects p
    INNER JOIN cus.clients c ON p.clientid = c.clientid
    INNER JOIN hr.employees e ON p.employeeid = e.employeeid
    INNER JOIN fin.payments pay ON p.projectid = pay.projectid
WHERE  p.projectid = @projectid
GROUP BY 
	p.ProjectID, p.ProjectName;
-------
TEST_2 1

exec TEST_2 @projectid = 2
-------------
execute TEST_2 @projectid = 2

--------------------------------------------------------------
-- CÂU 2: Nhân viên tham gia dự án với giờ làm > 5 giờ/ngày
-- - Liệt kê các nhân viên có tham gia dự án (JOIN TimeCardHours)
-- - Số giờ làm vượt quá 5 giờ/ngày
-- - Thể hiện: EmployeeID, FullName, Ngày làm việc, Số giờ làm
-- - Điều kiện lọc:
--    + BillableHours > 5
--    + ProjectID NOT NULL
--    + WorkDescription NOT NULL
--------------------------------------------------------------
SELECT 
    e.EmployeeID,
    e.FirstName + ' ' + e.LastName AS EmployeeName,
    th.DateWorked,
    th.BillableHours
FROM 
    hr.employees e
    INNER JOIN HR.timecards tc ON e.EmployeeID = tc.EmployeeID
    INNER JOIN HR.timecardhours th ON tc.TimeCardID = th.TimeCardID
WHERE 
    th.BillableHours > 5
    AND th.ProjectID IS NOT NULL
    AND th.WorkDescription IS NOT NULL;

--------------------------------------------------------------
-- CÂU 3: Chi phí phát sinh của dự án có thanh toán bằng thẻ tín dụng
-- - Liệt kê chi phí phát sinh (ExpenseDescription, ExpenseAmount)
-- - Kèm tên dự án (ProjectName)
-- - PaymentMethodID để biết thanh toán bằng thẻ tín dụng (PaymentMethodID = 1)
-- - Điều kiện lọc:
--    + PaymentMethodID = 1
--    + ExpenseAmount > 0
--------------------------------------------------------------
SELECT 
    te.timecardexpenseid,
    te.expensedescription,
    te.expenseamount,
    p.projectname,
    pay.paymentmethodid
FROM
    fin.timecardexpenses te
    INNER JOIN cus.projects p on te.projectid = p.projectid
    INNER JOIN fin.payments pay on p.projectid = pay.projectid
WHERE 
    pay.paymentmethodid = 1
    and te.expenseamount > 0;


--------------------------------------------------------------
-- CÂU 4: Dự án quản lý bởi nhân viên có BillingRate > 60 và BillingEstimate > 10,000
-- - Liệt kê các dự án
-- - Tên dự án, tên nhân viên quản lý, BillingRate, BillingEstimate
-- - Điều kiện lọc:
--    + BillingRate > 60
--    + BillingEstimate > 10000
--    + StartDate NOT NULL
--------------------------------------------------------------
SELECT 
    p.ProjectID,
    p.ProjectName,
    e.FirstName + ' ' + e.LastName AS ManagerName,
    e.BillingRate,
    p.BillingEstimate
FROM 
    cus.projects p
    INNER JOIN hr.employees e ON p.EmployeeID = e.EmployeeID
WHERE 
    e.BillingRate > 60
    AND p.BillingEstimate > 10000
	AND p.StartDate IS NOT NULL;


--------------------------------------------------------------
-- CÂU 5: Khách hàng đã thanh toán bằng thẻ tín dụng và có địa chỉ ở USA
-- - Liệt kê các khách hàng đã thanh toán qua thẻ tín dụng (PaymentMethodID = 1)
-- - Hiển thị: ClientID, CompanyName, City, PaymentAmount, PaymentMethodID
-- - Điều kiện lọc:
--    + PaymentMethodID = 1
--    + Country = 'USA'
--    + PaymentAmount > 0
--------------------------------------------------------------
SELECT 
    c.clientid,
    c.companyname,
    c.city,
    pay.paymentamount,
    pay.paymentmethodid
FROM 
    cus.clients c
    INNER JOIN cus.projects p ON c.clientid = p.clientid
    INNER JOIN fin.payments pay ON p.projectid = pay.projectid
WHERE 
    pay.paymentmethodid = 1
    AND c.country = 'USA'
    AND pay.paymentamount > 0;


-- ===============================================
-- TRUY VẤN TỔNG HỢP
-- CÂU 1: Tổng chi phí phát sinh theo từng dự án
-- Hiển thị: Tên dự án, Tổng chi phí
-- ===============================================
SELECT 
    p.ProjectName,
    SUM(te.ExpenseAmount) AS TotalExpense
FROM 
    [Cus].[Projects] p
    INNER JOIN [Fin].[TimeCardExpenses] te ON p.ProjectID = te.ProjectID
GROUP BY 
    p.ProjectName;

-- ===============================================
-- CÂU 2: Tổng số giờ làm việc của mỗi nhân viên
-- Hiển thị: Mã nhân viên, Họ tên, Tổng số giờ
-- ===============================================
SELECT 
    e.EmployeeID,
    e.FirstName + ' ' + e.LastName AS EmployeeName,
    SUM(th.BillableHours) AS TotalHours
FROM 
    [HR].[Employees] e
    INNER JOIN [HR].[TimeCards] tc ON e.EmployeeID = tc.EmployeeID
    INNER JOIN [HR].[TimeCardHours] th ON tc.TimeCardID = th.TimeCardID
GROUP BY 
    e.EmployeeID, e.FirstName, e.LastName;

-- ===============================================
-- CÂU 3: Tổng số tiền thanh toán theo từng phương thức thanh toán
-- Hiển thị: Tên phương thức, Tổng tiền thanh toán
-- ===============================================
SELECT 
    pm.Description AS PaymentMethod,
    --SUM(pay.PaymentAmount) AS TotalAmount
	FORMAT(SUM(pay.PaymentAmount), '#,###') AS sotien
FROM 
    [Fin].[Payments] pay
    INNER JOIN Fin.PaymentMethods pm ON pay.PaymentMethodID = pm.PaymentMethodID
GROUP BY 
    pm.Description;

-- ===============================================
-- CÂU 4: Số lượng dự án theo từng khách hàng
-- Hiển thị: Tên khách hàng, Số lượng dự án
-- ===============================================
SELECT 
    c.CompanyName,
    COUNT(p.ProjectID) AS TotalProjects
FROM 
    Cus.Clients c
    INNER JOIN Cus.Projects p ON c.ClientID = p.ClientID
GROUP BY 
    c.CompanyName;

-- ===============================================
-- CÂU 5: Trung bình số giờ làm việc mỗi ngày của từng dự án
-- Hiển thị: Tên dự án, Trung bình giờ làm việc/ngày
-- ===============================================
SELECT 
    p.ProjectName,
	FORMAT(AVG(th.BillableHours), '#,##') AS AvgHoursPerDay
FROM 
    Cus.Projects p
    INNER JOIN HR.TimeCardHours th ON p.ProjectID = th.ProjectID
GROUP BY 
    p.ProjectName;
-- ===============================================
-- Trigger kiểm tra: Không cho phép thêm nhân viên có BillingRate < 40
-- ===============================================
CREATE TRIGGER trg_CheckBillingRate
ON HR.Employees
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE BillingRate < 40)
    BEGIN
        RAISERROR('BillingRate must be at least 40.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO
-- Lỗi (BillingRate < 40)
INSERT INTO HR.Employees (FirstName, LastName, Title, Phone, BillingRate)
VALUES ('Low', 'Rate', 'Team Member', '555-6666', 30.00);
-- Kết quả: Lỗi “BillingRate must be at least 40.”

INSERT INTO HR.Employees (FirstName, LastName, Title, Phone, BillingRate)
VALUES ('Valid', 'User', 'Team Member', '555-6666', 50.00);
-- Kết quả: Thêm thành công
select*from [Fin].[Payments]
-- ===============================================
-- Trigger kiểm tra: Không cho phép cập nhật số tiền thanh toán âm trong bảng Payments
-- ===============================================
CREATE TRIGGER trg_ValidatePaymentDue
ON Fin.Payments
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE PaymentDue IS NOT NULL AND PaymentDue > PaymentAmount
    )
    BEGIN
        THROW 50002, '❌ PaymentDue must be less than or equal to PaymentAmount.', 1;
    END
END;


INSERT INTO Fin.Payments (ProjectID, PaymentAmount, PaymentDate, CreditCardNumber, CardHoldersName, CreditCardExpiryDate, PaymentMethodID, PaymentDue)
VALUES 
(1, 5000.00, '2025-07-10', '4111111111111111', 'John Doe', '2026-01-01', 1, 6000.00);
-- ❌ Lỗi: PaymentDue > PaymentAmount


INSERT INTO Fin.Payments 
(ProjectID, PaymentAmount, PaymentDate, CreditCardNumber, CardHoldersName, CreditCardExpiryDate, PaymentMethodID, PaymentDue)
VALUES 
(1, 5000.00, '2025-07-10', '4111111111111111', 'John Doe', '2026-01-01', 1, 3000.00);


-- ===============================================
-- Trigger kiểm tra: Không cho phép thêm chi phí nếu ExpenseAmount > 1000
-- ===============================================
CREATE TRIGGER trg_LimitExpenseAmount
ON Fin.TimeCardExpenses
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE ExpenseAmount > 1000)
    BEGIN
        RAISERROR('The expense must not exceed 1000.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;

select*from [Fin].[TimeCardExpenses]
INSERT INTO Fin.TimeCardExpenses (TimeCardID, ExpenseDate, ProjectID, ExpenseDescription, ExpenseAmount, ExpenseCodeID)
VALUES (1, '2025-06-20', 1, 'Unreasonable expense', 1500.00, 1);
-- Kết quả: Lỗi: "The expense must not exceed 1000."

INSERT INTO Fin.TimeCardExpenses (TimeCardID, ExpenseDate, ProjectID, ExpenseDescription, ExpenseAmount, ExpenseCodeID)
VALUES (1, '2025-06-20', 1, 'Reasonable expense', 500.00, 1);
-- Kết quả: Thêm thành công

-- Xem tất cả trigger trong database hiện tại
SELECT * FROM sys.triggers;

-- ===============================================
-- STORED PROCEDURE 1: Thủ tục liệt kê danh sách dự án theo mã khách hàng 
-- ===============================================
CREATE PROCEDURE sp_GetProjectsByClient
    @ClientID INT
AS
BEGIN
    SELECT 
        p.ProjectID,
        p.ProjectName,
        p.BillingEstimate,
        p.StartDate,
        p.EndDate
    FROM Cus.Projects p
    WHERE p.ClientID = @ClientID
END;
GO

-- Kiểm tra: lấy danh sách dự án của ClientID = 3
EXEC sp_GetProjectsByClient @ClientID = 3;
-- Kết quả: hiển thị các dự án thuộc khách hàng có mã 3

-- ===============================================
-- STORED PROCEDURE 2: Thủ tục thêm mới nhân viên, có kiểm tra BillingRate không được nhỏ hơn 40.
-- ===============================================
CREATE PROCEDURE sp_InsertEmployee
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Title NVARCHAR(100),
    @Phone NVARCHAR(20),
    @BillingRate DECIMAL(10,2)
AS
BEGIN
    IF @BillingRate < 40
    BEGIN
        RAISERROR('BillingRate must be at least 40.', 16, 1);
        RETURN;
    END

    INSERT INTO HR.Employees (FirstName, LastName, Title, Phone, BillingRate)
    VALUES (@FirstName, @LastName, @Title, @Phone, @BillingRate);
END;

-- Thử thêm nhân viên với BillingRate không hợp lệ
EXEC sp_InsertEmployee 
    @FirstName = 'Tom', 
    @LastName = 'Lee', 
    @Title = 'Team Member', 
    @Phone = '555-6666', 
    @BillingRate = 35.00;
-- Kết quả: lỗi 'BillingRate must be at least 40.'

-- Thử thêm nhân viên với BillingRate hợp lệ
EXEC sp_InsertEmployee 
    @FirstName = 'Tom', 
    @LastName = 'Lee', 
    @Title = 'Team Member', 
    @Phone = '555-7777', 
    @BillingRate = 55.00;
select*from [HR].[Employees]
-- ===============================================
-- STORED PROCEDURE 3: Thủ tục tính tổng số tiền đã thanh toán của một dự án 
-- ===============================================
CREATE PROCEDURE sp_GetTotalPaymentByProject
    @ProjectID INT
AS
BEGIN
    SELECT 
        p.ProjectID,
        p.ProjectName,
        SUM(pay.PaymentAmount) AS TotalPayment
    FROM Cus.Projects p
    LEFT JOIN Fin.Payments pay ON p.ProjectID = pay.ProjectID
    WHERE p.ProjectID = @ProjectID
    GROUP BY p.ProjectID, p.ProjectName
END;


-- Kiểm tra tổng tiền thanh toán của dự án ProjectID = 1
EXEC sp_GetTotalPaymentByProject @ProjectID = 1;
-- Kết quả: Hiển thị tổng tiền đã thanh toán của dự án đó.

-- ===============================================
-- FUNCTION 1: Hàm tính tổng chi phí (ExpenseAmount) của một dự án, dựa vào ProjectID truyền vào.
-- ===============================================
CREATE FUNCTION fn_TotalExpenseByProject (@ProjectID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2)
    
    SELECT @Total = SUM(ExpenseAmount)
    FROM Fin.TimeCardExpenses
    WHERE ProjectID = @ProjectID

    IF @Total IS NULL
        SET @Total = 0

    RETURN @Total
END;


-- Tính tổng chi phí của ProjectID = 1
SELECT dbo.fn_TotalExpenseByProject(1) AS TotalExpense;
-- Kết quả: Tổng chi phí phát sinh của dự án 1.

-- ===============================================
-- FUNCTION 2: Hàm ghép họ tên đầy đủ của nhân viên dựa vào EmployeeID.
-- ===============================================
CREATE FUNCTION fn_GetEmployeeFullName (@EmployeeID INT)
RETURNS NVARCHAR(200)
AS
BEGIN
    DECLARE @FullName NVARCHAR(200)
    
    SELECT @FullName = FirstName + ' ' + LastName
    FROM HR.Employees
    WHERE EmployeeID = @EmployeeID

    RETURN @FullName
END;
-- Lấy họ tên đầy đủ của nhân viên có EmployeeID = 1
SELECT dbo.fn_GetEmployeeFullName(1) AS FullName;
-- Kết quả: 'Alice Nguyen'

-- ===============================================
-- FUNCTION 3: Hàm kiểm tra dự án đã hoàn thành chưa. Nếu EndDate < GETDATE() thì trả về 'Completed', ngược lại 'In Progress'.
-- ===============================================
CREATE FUNCTION fn_ProjectStatus (@ProjectID INT)
RETURNS NVARCHAR(50)
AS
BEGIN
    DECLARE @Status NVARCHAR(50)

    SELECT @Status = 
        CASE 
            WHEN EndDate < GETDATE() THEN 'Completed'
            ELSE 'In Progress'
        END
    FROM Cus.Projects
    WHERE ProjectID = @ProjectID

    RETURN @Status
END;
-- Kiểm tra trạng thái dự án ProjectID = 1
SELECT dbo.fn_ProjectStatus(1) AS ProjectStatus;
-- Kết quả: 'Completed' hoặc 'In Progress' tùy theo ngày thực hiện kiểm tra

-- ===============================================
-- Cau 8: trong pdf
-- ===============================================
SELECT 
    p.ProjectID AS [Project ID],
    p.ProjectName AS [Project Name],
    e.FirstName + ' ' + e.LastName AS [Employee Name],
    e.Title AS [Employee Title]
FROM 
    Cus.Projects p
INNER JOIN 
    HR.Employees e ON p.EmployeeID = e.EmployeeID;

-- ===============================================
-- Cau 9: trong pdf
-- ===============================================
create role clerk; -- Role thư ký : chỉ được thêm, xem,cập nhật trên các bảng Project,TimeCard,TimeCardExpense,TimeCardHours, các bảng còn lại chỉ được xem  
GRANT SELECT, INSERT, UPDATE ON Cus.Projects TO clerk;
GRANT SELECT, INSERT, UPDATE ON HR.TimeCards TO clerk;
GRANT SELECT, INSERT, UPDATE ON HR.TimeCardHours TO clerk;
GRANT SELECT, INSERT, UPDATE ON Fin.TimeCardExpenses TO clerk;
GRANT SELECT ON Cus.Clients TO clerk;
GRANT SELECT ON HR.Employees TO clerk;
GRANT SELECT ON Fin.PaymentMethods TO clerk;
GRANT SELECT ON Fin.Payments TO clerk;
GRANT SELECT ON Fin.WorkCodes TO clerk;
GRANT SELECT ON Fin.ExpenseCodes TO clerk;


create role Admin ; ---Role Admin có mọi quyền trong database 
GRANT CONTROL on DATABASE::[TimeCard] TO Admin;



create role Employee; ---Role employee chỉ có quyền xem,thêm, cập nhật bảng TimeCard và TimeCardDetail và chỉ có thể xem được các bảng Project,WorkCode
GRANT SELECT,INSERT,UPDATE ON HR.TimeCards TO Employee ;
GRANT SELECT,INSERT,UPDATE ON HR.TimeCardHours TO Employee ;
GRANT SELECT ON Fin.WorkCodes TO Employee;
GRANT SELECT ON Cus.Projects TO Employee;


SELECT name AS RoleName
FROM sys.database_principals
WHERE type = 'R'  -- R = database role
  AND name IN ('clerk', 'Admin', 'Employee');

  SELECT name AS RoleName, type_desc 
FROM sys.database_principals
WHERE type = 'R';


CREATE LOGIN Nhi WITH PASSWORD = 'Nhi@123';
CREATE LOGIN Phuc WITH PASSWORD = 'Phuc@123';
CREATE LOGIN TPhat WITH PASSWORD = 'TPhat@123';


-- tao ng dung (user)
CREATE USER Nhi FOR LOGIN Nhi;
CREATE USER Phuc FOR LOGIN Phuc;
CREATE USER TPhat FOR LOGIN TPhat;


-- Cap quyen
ALTER ROLE admin ADD MEMBER Nhi;
ALTER ROLE clerk ADD MEMBER Phuc;
ALTER ROLE Employee ADD MEMBER TPhat;

-- xem role cua tat ca user
SELECT 
	mp.name AS UserName,
    dp.name AS RoleName
    
FROM 
    sys.database_role_members drm
    JOIN sys.database_principals dp ON drm.role_principal_id = dp.principal_id
    JOIN sys.database_principals mp ON drm.member_principal_id = mp.principal_id
ORDER BY UserName, RoleName;

-- ===============================================
-- Cau 10: Ma Hoa trong pdf
-- ===============================================
-- Xem cac ten khoa da sd trong dtb
select * from sys.symmetric_keys
where symmetric_key_id = 101

-- ma hoa cot city cua bang clients
--step 1:Ma Hoa Doi Xung
CREATE SYMMETRIC KEY TC001
WITH ALGORITHM = AES_128
ENCRYPTION BY PASSWORD = 'Nhom@.9'

--step2
open symmetric key TC001
DECRYPTION by PASSWORD = 'Nhom@.9'

--step 3: thuc hien ma hoa tren du lieu
select * from [Cus].[Clients]
Alter table [Cus].[Clients] alter column [City] varchar(150) not null

update [Cus].[Clients]
set [City] = encryptbykey(key_guid('TC001' ),[City])

--giai ma hoa
update [Cus].[Clients]
set [City] = convert (varchar (100), decryptbykey ([City]));

CLOSE SYMMETRIC KEY TC001;


-- ma hoa cot Address cua bang Clients
-- step 1
CREATE SYMMETRIC KEY PH002
WITH ALGORITHM = AES_128
ENCRYPTION BY PASSWORD = 'Nhom@.9'

-- step 2
open symmetric key PH002
decryption by password = 'Nhom@.9'

-- step 3
select * from [Cus].[Clients]
alter table [Cus].[Clients] alter column [Address] varchar (200) not null

update [Cus].[Clients]
set [Address] = encryptbykey(key_guid('PH002'),[Address])

-- giai ma hoa
update [Cus].[Clients]
set [Address] = convert (varchar (150), decryptbykey ([Address]));

CLOSE SYMMETRIC KEY PH002;

-- ma hoa cot WorkDescription cua bang TimeCardHours
-- step 1
CREATE SYMMETRIC KEY WD003
WITH ALGORITHM = AES_128
ENCRYPTION BY PASSWORD = 'Nhom@.9'

-- step 2
open symmetric key WD003
decryption by password = 'Nhom@.9'

-- step 3
select * from [HR].[TimeCardHours]
alter table [HR].[TimeCardHours] alter column [WorkDescription] varchar (300) not null

update [HR].[TimeCardHours]
set [WorkDescription] = encryptbykey(key_guid('WD003'),[WorkDescription])

-- giai ma hoa
update [HR].[TimeCardHours]
set [WorkDescription] = convert (varchar (200), decryptbykey ([WorkDescription]));

CLOSE SYMMETRIC KEY WD003;

-- ===============================================
-- Cau 11: trong pdf
-- ===============================================

BACKUP DATABASE TimeCard
TO DISK = 'C:\DatabaseBackups\TimeCard.bak'
WITH FORMAT, INIT, NAME = 'Full Backup of TimeCard';








