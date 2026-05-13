create database ss16;
use ss16;

-- tạo bảng vehicles
create table vehicles (
    vehicle_id varchar(10) primary key,
    vehicle_name varchar(100) not null,
    vehicle_type varchar(20) check (vehicle_type in ('Sedan', 'SUV', 'Van', 'Hatchback')),
    daily_rate decimal(10,2) check (daily_rate > 0),
    status varchar(20)default 'Available'
    check (status in ('Available', 'Rented', 'Maintenance'))
);

-- tạo bảng khách hàng
create table clients (
    client_id varchar(10) primary key,
    full_name varchar(100) not null,
    citizen_id varchar(20) unique,
    phone_number varchar(20),
    register_date date default (current_date)
);

-- tạo bảng đơn thuê xe
create table rentals (
    rental_id varchar(10) primary key,
    client_id varchar(10),
    vehicle_id varchar(10),
    start_date date,
    expected_return_date date,
    total_amount decimal(10,2) check (total_amount >= 0),
    status varchar(20)default 'Active' check (status in ('Active', 'Completed', 'Cancelled')),
    foreign key (client_id) references clients(client_id),
    foreign key (vehicle_id) references vehicles(vehicle_id)
);

-- tạo bảng thanh toán
create table payments (
    payment_id varchar(10) primary key,
    rental_id varchar(10),
    payment_date date,
    amount decimal(10,2) check (amount > 0),
    method varchar(20) check (method in ('Cash', 'Card', 'Transfer')),
    foreign key (rental_id) references rentals(rental_id)
);

-- tạo bảng nhật ký bảo trì
create table maintenance_logs (
    log_id int primary key auto_increment,
    vehicle_id varchar(10),
    description varchar(255),
    maintenance_date date,
    cost decimal(10,2) default 0 check (cost >= 0),
    foreign key (vehicle_id) references vehicles(vehicle_id)
);

-- THÊM DỮ LIỆU

insert into vehicles (vehicle_id,vehicle_name,vehicle_type,daily_rate,status)
values
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

insert into clients (client_id,full_name,citizen_id,phone_number,register_date)
values
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

insert into rentals (rental_id,client_id,vehicle_id,start_date,expected_return_date,total_amount,status)
values
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

insert into payments (payment_id,rental_id,payment_date,amount,method)
values
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

insert into maintenance_logs (log_id,vehicle_id,description,maintenance_date,cost)
values
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);

-- cập nhật tăng giá thuê xe suv thêm 10%
update vehicles
set daily_rate = daily_rate * 1.1
where vehicle_type = 'SUV';

-- xóa nhật ký bảo trì có chi phí dưới 500000
delete from maintenance_logs
where cost < 500000
and maintenance_date < '2024-01-01';

-- PHẦN 2
-- câu 1
-- liệt kê đơn thuê quý 1 năm 2025 
select *
from rentals
where start_date between '2025-01-01' and '2025-03-31';


-- câu 2
-- tìm khách hàng tên bắt đầu bằng nguyen
select full_name,phone_number
from clients
where full_name like 'Nguyen%'
and year(register_date) < 2025;


-- câu 3
-- sắp xếp hóa đơn theo số tiền giảm dần
select *
from payments
order by amount desc
limit 4 offset 2;


-- PHẦN 3 
-- câu 1
-- hiển thị danh sách xe và thông tin thuê
select v.vehicle_name,v.vehicle_type,r.start_date,r.total_amount
from vehicles v
left join rentals r
on v.vehicle_id = r.vehicle_id;


--  câu 2
-- thống kê tổng tiền thanh toán của khách hàng
select c.full_name, sum(p.amount) as total_payment
from clients c
join rentals r
on c.client_id = r.client_id
join payments p
on r.rental_id = p.rental_id
group by c.full_name
having sum(p.amount) > 2000000;


-- câu 3
-- tìm loại xe được thuê nhiều nhất
select v.vehicle_type,count(r.rental_id) as total_rentals
from vehicles v
join rentals r
on v.vehicle_id = r.vehicle_id
group by v.vehicle_type
order by total_rentals desc
limit 1;


-- PHẦN 4 
-- câu 1
-- tạo composite index
create index idx_rental_dates
on rentals(start_date, expected_return_date);


-- câu 2
-- tạo view thống kê trạng thái xe
create view vw_vehicle_status_summary as
select v.vehicle_name, v.vehicle_type, count(r.rental_id) as total_rental_times, ifnull(sum(r.total_amount), 0) as total_revenue
from vehicles v
left join rentals r
on v.vehicle_id = r.vehicle_id
group by v.vehicle_id, v.vehicle_name, v.vehicle_type;



drop database ss16;