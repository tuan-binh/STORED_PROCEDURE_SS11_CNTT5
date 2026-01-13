create database quan_ly_ban_hang;
use quan_ly_ban_hang;

create table accounts (
	id int primary key auto_increment,
    full_name varchar(255),
    username varchar(255),
    password varchar(255)
);

-- Tạo procedure chức năng đăng nhập
DELIMITER //
CREATE PROCEDURE PROC_SIGN_IN( 
	IN in_username varchar(255), 
	IN in_password varchar(255) 
)
BEGIN
	
    -- BODY
    SELECT * FROM accounts WHERE username = in_username AND password = in_password;
    
END //
DELIMITER ;

CALL PROC_SIGN_IN('hieu123','1234567');

ALTER TABLE accounts ADD COLUMN balance DOUBLE;

-- tạo procedure chức năng đăng ký và 
-- có tham số in (full_name, username, password) 
-- và out là id vừa thêm

DELIMITER //
CREATE PROCEDURE PROC_SIGN_UP(
	IN in_full_name varchar(255),
    IN in_username varchar(255),
    IN in_password varchar(255),
    OUT last_id INT
)
BEGIN
	
    -- Câu lệnh INSERT
    INSERT INTO accounts (full_name, username, password) VALUES 
    (in_full_name,in_username,in_password);
    
    -- Câu lệnh gán vào biến OUT và có 
    -- hàm last_insert_id() sẽ trả về giá trị id vừa tự sinh
    SET last_id = last_insert_id();
    
END //

CALL PROC_SIGN_UP(
	'Nguyen Thanh Tung',
    'tungbuckgfoi',
    '123456',
    @last_id
);

SELECT @last_id;


-- YÊU CẦU: Chức năng nạp tiền truyền vào số dư và 
-- số tiền cần nạp và lấy ra số dư sau khi thay đổi

DELIMITER //
CREATE PROCEDURE PROC_DEPOSIT (
	IN deposit_value DOUBLE, -- giá trị tiền cần nạp vào tk
	INOUT current_balance DOUBLE, -- số tiền hiện tại
	IN account_id INT
)
BEGIN
	IF (deposit_value < 0) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nạp tiền không được âm';
    ELSE 
		SET current_balance = current_balance + deposit_value;
		UPDATE accounts SET balance = current_balance WHERE id = account_id;
    END IF;
	
END //

SET @my_balance = 0;

SELECT balance into @my_balance FROM accounts WHERE id = 2;

CALL PROC_DEPOSIT(
	5000,
    @my_balance,
    2
);

SELECT @my_balance;

DROP PROCEDURE PROC_DEPOSIT;