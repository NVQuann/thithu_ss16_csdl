drop database CarRentalManagement;
create database CarRentalManagement;
use CarRentalManagement;

-- Tạo bảng Vehicles
create table Vehicles (
    vehicle_id varchar(10) primary key,
    vehicle_name varchar(100) not null,
    vehicle_type enum('Sedan', 'SUV', 'Van', 'Hatchback') not null,
    daily_rate decimal(12,0) not null check (daily_rate > 0),
    `status` enum('Available', 'Rented', 'Maintenance') default 'Available'
);

-- Tạo bảng Clients
create table Clients (
    client_id varchar(10) primary key,
    full_name varchar(100) not null,
    citizen_id varchar(20) unique not null,
    phone_number varchar(15),
    register_date date default (current_date)
);

-- Tạo bảng Rentals
create table Rentals (
    rental_id varchar(10) primary key,
    client_id varchar(10),
    vehicle_id varchar(10),
    start_date date not null,
    expected_return_date date not null,
    total_amount decimal(12,0) check (total_amount >= 0),
    `status` enum('Active', 'Completed', 'Cancelled') default 'Active',
	foreign key (client_id) references Clients(client_id),
	foreign key (vehicle_id) references Vehicles(vehicle_id)
);

-- Tạo bảng Payments
create table Payments (
    payment_id varchar(10) primary key,
    rental_id varchar(10),
    payment_date date not null,
    amount decimal(12,0) not null check (amount > 0),
    method enum('Cash', 'Card', 'Transfer') not null,
	foreign key (rental_id) references Rentals(rental_id)
);

-- Tạo bảng Maintenance_Logs
create table Maintenance_Logs (
    log_id int auto_increment primary key,
    vehicle_id varchar(10),
    `description` varchar(255),
    maintenance_date date,
    cost decimal(12,0) default 0 check (cost >= 0),
	foreign key (vehicle_id) references Vehicles(vehicle_id)
);

-- Chèn dữ liệu Vehicles
insert into Vehicles
values
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

-- Chèn dữ liệu Clients
insert into Clients
values
('C001', 'Nguyen Van An', 001199900001, '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', 001198800002, '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', 001200000003, '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', 001199500004, '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', 001200100005, '0779998881', '2026-01-01');

-- Chèn dữ liệu Rentals
insert into Rentals
values
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

-- Chèn dữ liệu Payments
insert into Payments
values
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

-- Chèn dữ liệu Maintenance_Logs
insert into Maintenance_Logs(log_id, vehicle_id, `description`, maintenance_date, cost)
values
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);

-- Cập nhật 
update Vehicles
set daily_rate = daily_rate * 1.1
where vehicle_type = 'SUV';

-- Xóa
delete from Maintenance_Logs
where cost < 500000
and maintenance_date < '2024-01-01';

-- Phần 2: Truy vấn cơ bản
-- Câu 1
select *
from Rentals
where start_date between '2025-01-01' and '2025-03-31';

-- Câu 2
select full_name, phone_number
from Clients
where full_name like 'Nguyen%' and year(register_date) < 2025;

-- Câu 3
select *
from Payments
order by amount desc
limit 4 offset 2;

-- Phần 3: Truy vấn nâng cao
-- Câu 1
select v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
from Vehicles v
left join Rentals r on v.vehicle_id = r.vehicle_id;

-- Câu 2
select c.full_name, sum(p.amount)
from Clients c
join Rentals r on c.client_id = r.client_id
join Payments p on r.rental_id = p.rental_id
group by c.client_id, c.full_name
having sum(p.amount) > 20000000;

-- Câu 3
select v.vehicle_type, count(r.rental_id) 'total_rentals'
from Vehicles v
join Rentals r on v.vehicle_id = r.vehicle_id
group by v.vehicle_type
order by total_rentals desc
limit 1;

-- Phần 4: index, view
-- Câu 1
create index idx_rental_dates on Rentals(start_date, expected_return_date);

-- Câu 2
create view vw_vehicle_status_summary as
select v.vehicle_name, v.vehicle_type, count(r.rental_id), sum(r.total_amount)
from Vehicles v
left join Rentals r
on v.vehicle_id = r.vehicle_id
group by v.vehicle_id, v.vehicle_name, v.vehicle_type;

select * from vw_vehicle_status_summary;

-- Phần 5: trigger
-- Câu 1
delimiter //
create trigger trg_after_payment_insert
after insert on Payments
for each row
begin
    update Rentals
    set status = 'Completed'
    where rental_id = new.rental_id;

    update vehicles
    set status = 'Available'
    where vehicle_id = (select vehicle_id
        from rentals
        where rental_id = new.rental_id);
end //
delimiter ;

-- Câu 2
delimiter //
create trigger trg_prevent_delete_active_client
before delete on clients
for each row
begin
	if old.status = 'Active' then signal sqlstate '4500'
    set message_text = 'Lỗi';
    end if;
end //
delimiter ;

-- Phần 6:
-- Câu 1
delimiter //
create procedure sp_get_vehicle_availability(in p_vehicle_id varchar(10), out p_message varchar(50))
begin

end //
delimiter ;

-- Câu 2
delimiter //
create procedure sp_create_rental_transaction(
    in p_client_id varchar(10),
    in p_vehicle_id varchar(10),
    in p_rental_days int,
    out p_message varchar(100)
)
begin

end //

delimiter ;

