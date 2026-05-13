CREATE DATABASE ss08_btvn;
USE ss08_btvn;

CREATE TABLE Patients (
    Patient_ID VARCHAR(10) PRIMARY KEY,       
    Patient_Name NVARCHAR(100) NOT NULL,   
    Patient_DOB DATE,                        
    Patient_Phone VARCHAR(15),           
    Patient_Address NVARCHAR(255)        
);

CREATE TABLE Doctors (
    Doctor_ID VARCHAR(10) PRIMARY KEY,      
    Doctor_Name NVARCHAR(100) NOT NULL,     
    Doctor_Specialty NVARCHAR(100),        
    Doctor_Experience INT,                
    Doctor_Status BIT                   
);

CREATE TABLE Appointments (
    App_ID VARCHAR(10) PRIMARY KEY,          
    Patient_ID VARCHAR(10),                  
    Doctor_ID VARCHAR(10),                 
    App_Date DATE,                          
    App_Cost DECIMAL(18, 2),                
    App_Status NVARCHAR(50),                
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctors(Doctor_ID)
);

CREATE TABLE Prescriptions (
    Pres_ID INT PRIMARY KEY AUTO_INCREMENT,
    App_ID VARCHAR(10) UNIQUE,              
    Pres_Medicine_Details VARCHAR(200),     
    Pres_Total_Meds_Cost DECIMAL(18, 2),     
    FOREIGN KEY (App_ID) REFERENCES Appointments(App_ID)
);


INSERT INTO Patients VALUES 
('BN001', 'Nguyễn Thị Hà', '2000-05-15', '0901111222', 'Hà Nội'),
('BN002', 'Trần Thu Bình', '1998-08-20', '0912222333', 'Hải Phòng'),
('BN003', 'Lê Văn Chiến', '1999-07-26', '0983333444', 'Hà Nội'),
('BN004', 'Nguyễn Xuân Bách', '1998-03-31', '0964444555', 'Đà Nẵng'),
('BN005', 'Trần Minh Cường', '1995-02-19', '0975555666', 'Hà Nội');

INSERT INTO Doctors VALUES 
('BS001', 'Nguyễn Lân Việt', 'Tim mạch', 18, 1),
('BS002', 'Trần Ngọc Lương', 'Ngoại khoa', 15, 1),
('BS003', 'Nguyễn Chấn Hùng', 'Ung Bướu', 16, 0),
('BS004', 'Nguyễn Văn Liệu', 'Thần Kinh', 13, 1),
('BS005', 'Nguyễn Viết Tiến', 'Phụ khoa', 12, 1);

INSERT INTO Appointments VALUES 
('PK001', 'BN001', 'BS001', '2026-05-13', 500000, 'Completed'),
('PK002', 'BN002', 'BS002', '2026-04-16', 300000, 'Completed'),
('PK003', 'BN001', 'BS003', '2026-03-29', 700000, 'Completed'),
('PK004', 'BN003', 'BS001', '2026-05-13', 400000, 'Pending'),
('PK005', 'BN004', 'BS004', '2026-04-12', 200000, 'Cancelled'),
('PK006', 'BN002', 'BS002', '2026-05-08', 300000, 'Completed');

INSERT INTO Prescriptions (App_ID, Pres_Medicine_Details, Pres_Total_Meds_Cost) VALUES 
('PK001', 'Aspirin, Beta-blocker', 1500000),
('PK002', 'Vitamin C, Paracetamol', 130000),
('PK003', 'Neurobion, Ginkgo Biloba', 3500000);

UPDATE Appointments 
SET App_Cost = App_Cost + 50000 
WHERE Doctor_ID IN (SELECT Doctor_ID FROM Doctors WHERE Doctor_Specialty = 'Tim mạch');

DELETE FROM Prescriptions WHERE App_ID IN (SELECT App_ID FROM Appointments WHERE Doctor_ID = 'BS001');
DELETE FROM Appointments WHERE Doctor_ID = 'BS001';
DELETE FROM Doctors WHERE Doctor_ID = 'BS001';



-- 1. Danh sách phiếu khám đã hoàn thành, ngày mới nhất lên đầu
SELECT App_ID, Doctor_ID, App_Date, App_Cost 
FROM Appointments 
WHERE App_Status = 'Completed' 
ORDER BY App_Date DESC;

-- 2. Tìm bệnh nhân quên mã ở Hà Nội, SĐT bắt đầu bằng 090
SELECT Patient_ID, Patient_Phone, Patient_Name 
FROM Patients 
WHERE Patient_Address = 'Hà Nội' AND Patient_Phone LIKE '090%';

-- 3. Phân trang: Lấy 3 người tiếp theo (sau 2 người đầu tiên)
SELECT Patient_ID, Patient_Name, Patient_DOB 
FROM Patients 
LIMIT 3 OFFSET 2;


-- 1. Tính tổng tiền cần thu (Tiền khám + Tiền thuốc). Xử lý NULL nếu không có đơn thuốc
SELECT 
    p.Patient_ID, p.Patient_Name, d.Doctor_Name,
    (a.App_Cost + COALESCE(pr.Pres_Total_Meds_Cost, 0)) AS Tong_Tien_Phai_Thu
FROM Patients p
JOIN Appointments a ON p.Patient_ID = a.Patient_ID
JOIN Doctors d ON a.Doctor_ID = d.Doctor_ID
LEFT JOIN Prescriptions pr ON a.App_ID = pr.App_ID;

-- 2. Thống kê KPI bác sĩ: Tổng lượt khám và doanh thu (chỉ bác sĩ có từ 2 lượt khám trở lên)
SELECT d.Doctor_ID, d.Doctor_Name, COUNT(a.App_ID) AS So_Luot_Kham, SUM(a.App_Cost) AS Tong_Doanh_Thu
FROM Doctors d
JOIN Appointments a ON d.Doctor_ID = a.Doctor_ID
GROUP BY d.Doctor_ID, d.Doctor_Name
HAVING COUNT(a.App_ID) >= 2;

-- 3. Thanh tra: Phiếu khám "Hoàn thành" nhưng không có đơn thuốc trên hệ thống
SELECT a.App_ID, a.Patient_ID, a.App_Date
FROM Appointments a
LEFT JOIN Prescriptions pr ON a.App_ID = pr.App_ID
WHERE a.App_Status = 'Completed' AND pr.Pres_ID IS NULL;



-- 1. Bác sĩ gạo cội: Kinh nghiệm > mức trung bình của bệnh viện
SELECT Doctor_ID, Doctor_Name, Doctor_Experience 
FROM Doctors 
WHERE Doctor_Experience > (SELECT AVG(Doctor_Experience) FROM Doctors);

-- 2. Marketing: Danh sách bệnh nhân đã đặt lịch nhưng chưa khám (Pending)
SELECT DISTINCT p.Patient_ID, p.Patient_Name, p.Patient_Phone 
FROM Patients p
JOIN Appointments a ON p.Patient_ID = a.Patient_ID
WHERE a.App_Status = 'Pending';

-- 3. Kiểm toán: Lấy phiếu khám có chi phí khám đắt nhất
SELECT p.Patient_Name, d.Doctor_Name, a.App_Date, a.App_Cost
FROM Appointments a
JOIN Patients p ON a.Patient_ID = p.Patient_ID
JOIN Doctors d ON a.Doctor_ID = d.Doctor_ID
ORDER BY a.App_Cost DESC 
LIMIT 1;

-- 4. Bệnh nhân VIP: Những người có tổng mức chi trả cao nhất (Khám + Thuốc)
SELECT 
    p.Patient_ID, p.Patient_Name, p.Patient_Phone, p.Patient_Address,
    SUM(a.App_Cost + COALESCE(pr.Pres_Total_Meds_Cost, 0)) AS Tong_Chi_Tra
FROM Patients p
JOIN Appointments a ON p.Patient_ID = a.Patient_ID
LEFT JOIN Prescriptions pr ON a.App_ID = pr.App_ID
GROUP BY p.Patient_ID, p.Patient_Name, p.Patient_Phone, p.Patient_Address
ORDER BY Tong_Chi_Tra DESC;