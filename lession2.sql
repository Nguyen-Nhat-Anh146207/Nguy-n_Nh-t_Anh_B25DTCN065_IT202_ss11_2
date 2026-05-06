CREATE DATABASE session10_02;
USE session10_02;

CREATE TABLE Patients (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100),
    Phone VARCHAR(15),
    Age INT,
    Address VARCHAR(255)
);

-- Procedure tạo 500.000 dữ liệu
DELIMITER //

CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (CONCAT('Patient ', i),
            CONCAT('090', LPAD(i, 7, '0')), FLOOR(RAND()*100), 'Ho Chi Minh City');
        
        SET i = i + 1;
    END WHILE;
END //

DELIMITER ;

CALL SeedPatients();

-- Test tốc độ SELECT chưa có index
SELECT * 
FROM Patients
WHERE Phone = '0900000123';

EXPLAIN ANALYZE
SELECT * 
FROM Patients
WHERE Phone = '0900000123';
-- tạo index
CREATE INDEX idx_phone ON Patients(Phone);
-- Test lại SELECT khi có index 
SELECT * 
FROM Patients
WHERE Phone = '0900000123';

EXPLAIN ANALYZE
SELECT * 
FROM Patients
WHERE Phone = '0900000123';
-- Tạo procedure insert 1000 dòng 
DELIMITER //

CREATE PROCEDURE InsertTest()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (CONCAT('New Patient ', i),
            CONCAT('099', FLOOR(RAND()*10000000)), FLOOR(RAND()*100),'Ha Noi');

        SET i = i + 1;
    END WHILE;
END //

DELIMITER ;
CALL InsertTest();
/*
Việc tạo Index trên cột Phone giúp giảm thời gian truy vấn từ vài giây xuống vài mili-giây.
 Tuy nhiên, chi phí phải trả là tốc độ INSERT/UPDATE giảm do hệ thống cần duy trì cấu trúc Index.
 Trong hệ thống bệnh viện, nơi thao tác tìm kiếm bệnh nhân diễn ra thường xuyên hơn so với thêm mới, việc đánh Index là hoàn toàn hợp lý và cần thiết.
*/