/* =====================================================
   KIỂM TRA THỰC HÀNH KẾT THÚC MÔN CSDL  Đề 002
   ===================================================== */
create database mysql_HN_K24_CNTT3_HoangNguyenDuc_002 ;
use mysql_HN_K24_CNTT3_HoangNguyenDuc_002 ;

create table Customers(
	Customer_ID varchar(255) primary key ,
	Full_Name varchar(255) not null,
	Phone_Number char(10) not null Unique,
	Email varchar(255) not null,
	Join_Date datetime default current_timestamp
);
create table Insurance_Packages(
	Package_ID varchar(255) primary key ,
	Package_Name varchar(255) not null,
	Max_Limit int not null check(Max_Limit > 0),
	Base_Premium int not null 
);
create table Policies(
	Policy_ID varchar(255) primary key ,
	Customer_ID varchar(255), 
	foreign key(Customer_ID)references Customers(Customer_ID),
	Package_ID varchar(255),
	 foreign key(Package_ID)references Insurance_Packages(Package_ID),
	Start_Date date ,
	End_Date date ,
	Status enum('Expired','Active','Cancelled')
);
create table Claims(
	Claim_ID varchar(255) primary key ,
	Policy_ID varchar(255),
	foreign key(Policy_ID) references Policies(Policy_ID),
	Claim_Date date ,
	Claim_Amount int check(Claim_Amount > 0) ,
	Status enum('Pending', 'Approved', 'Rejected')
);
create table Claim_Processing_Log(
	Log_ID varchar(255) primary key ,
	Claim_ID varchar(255) ,
	foreign key(Claim_ID) references Claims(Claim_ID) ,
	Action_Detail text ,
	Recorded_At datetime ,
	Processor varchar(255)
);

-- insert 
insert into  Customers(Customer_ID,Full_Name,Phone_Number,Email,Join_Date)
values 	('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
		('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
        ('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
        ('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
        ('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

insert into Insurance_Packages(Package_ID,Package_Name,Max_Limit,Base_Premium )
values	('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
		('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
        ('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
        ('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
        ('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);

insert into Policies(Policy_ID,Customer_ID,Package_ID,Start_Date,End_Date,Status)
values 	('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
		('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
		('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
		('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
		('POL105','C005','PKG01','2026-01-01','2027-01-01','Active') ;
insert into Claims(Claim_ID,Policy_ID,Claim_Date,Claim_Amount,Status)
values  ('CLM901','POL102','2024-06-15',12000000,'Approved'),
		('CLM902','POL103','2025-10-20',50000000,'Pending'),
        ('CLM903','POL101','2024-11-05',5500000,'Approved'),
        ('CLM904','POL105','2026-01-15',2000000,'Rejected'),
        ('CLM905','POL102','2025-02-10',120000000,'Approved');
insert into Claim_Processing_Log(Log_ID,Claim_ID,Action_Detail,Recorded_At,Processor)
values  ('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
		('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
		('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
		('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
		('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');

/*  - Viết câu lệnh tăng phí bảo hiểm cơ bản thêm 
15% cho các gói bảo hiểm có hạn mức chi trả trên 500.000.000 VNĐ.*/
 update Insurance_Packages
 set Base_Premium=Base_Premium * 0.15
 where Max_Limit > 500000000;
 /*  - Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày 20/6/2025.*/
  delete from Claim_Processing_Log
 where Recorded_At < '2025-6-20' ;
/*  - Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.*/
select * from Policies where Status= 'active' and End_Date between '2026-1-1' and '2026-12-31';
/*
  - Câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và
  tham gia bảo hiểm từ năm 2025 trở lại đây.*/
  
select Full_Name as'ho ten',Email as'email' from customers
where Full_Name like '%Hoang%' and Join_Date > '2025-1-1';

/*  - Câu 3: Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất,
 bỏ qua yêu cầu cao nhất (lấy từ vị trí số 2 đến số 4).*/
select * from Claims order by Claim_Amount desc limit 3 offset 1 ;




/*  - Câu 1: Sử dụng JOIN để hiển thị: Tên khách hàng,
 Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).*/
select c.Full_Name,ip.Package_Name,p.Start_Date,cl.Claim_Amount
 from policies p 	join customers c on p.Customer_ID=c.Customer_ID 
					join Insurance_Packages ip on p.Package_ID= ip.Package_ID
                    join claims cl on p.Policy_ID =cl.Policy_ID;


/*PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)*/
/*  - Câu 1: Tạo Composite Index tên idx_policy_status_date 
trên bảng Policies cho hai cột: status và start_date.*/

create index  idx_policy_status_date on Policies(status,start_date);
/*
  - Câu 2: Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng,
  Số lượng hợp đồng đang sở hữu, và Tổng phí bảo hiểm định kỳ họ phải trả.
*/

create view vw_customer_summary 
as
select 
c.Full_Name as'ten khach hang',
count(p.Customer_ID ) as'so luong hop dong',
sum(ip.Base_Premium)
 from customers c join policies p on c.Customer_ID=p.Customer_ID
					join Insurance_Packages ip on p.Package_ID=ip.Package_ID
 group by p.Customer_ID ,c.Full_Name ;














