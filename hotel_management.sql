create database hotel_management_db;
use hotel_management_db;

-- bảng khách hàng
create table customers (
    customer_id int primary key auto_increment,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15),
    loyalty_points int default 0 check (loyalty_points >= 0)
);

-- bảng hồ sơ khách hàng
create table customer_profiles (
    profile_id int primary key auto_increment,
    customer_id int not null,
    address varchar(255),
    date_of_birth date,
    citizen_id varchar(20) unique,

    foreign key (customer_id)
        references customers(customer_id)
);

-- bảng phòng khách sạn
create table rooms (
    room_id int primary key auto_increment,
    room_name varchar(100) not null,
    room_type enum('standard', 'deluxe', 'suite') not null,
    price_per_night decimal(10,2) not null check (price_per_night > 0),
    room_status enum('available', 'occupied', 'maintenance') default 'available'
);

-- bảng đặt phòng
create table bookings (
    booking_id int primary key auto_increment,
    customer_id int not null,
    check_in datetime not null,
    check_out datetime not null,
    total_cost decimal(12,2),
    booking_status enum('pending', 'completed', 'cancelled') default 'pending',

    foreign key (customer_id) references customers(customer_id)
);

-- bảng nhật ký phòng
create table room_logs (
    log_id int primary key auto_increment,
    room_id int not null,
    action_type enum('check-in', 'check-out', 'maintenance', 'cancelled') not null,
    change_reason varchar(255),
    created_at datetime default current_timestamp,

    foreign key (room_id) references rooms(room_id)
);

insert into customers (customer_id, full_name, email, phone, loyalty_points)
values
(1, 'nguyen van a', 'anv@gmail.com', '901234567', 150),
(2, 'tran thi b', 'btt@gmail.com', '912345678', 500),
(3, 'le van c', 'clc@yahoo.com', '922334455', 0),
(4, 'pham minh d', 'dpham@hotmail.com', '933445566', 1000),
(5, 'hoang anh e', 'ehoang@gmail.com', '944556677', 20);

insert into customer_profiles (profile_id, customer_id, address, date_of_birth, citizen_id)
values
(101, 1, '123 le loi, q1, hcm', '1990-05-15', '1234'),
(102, 2, '456 nguyen hue, q1, hcm', '1985-10-20', '2345'),
(103, 3, '789 phan chu trinh, da nang', '1995-12-01', '3456'),
(104, 4, '101 hoang hoa tham, ha noi', '1988-03-25', '4567'),
(105, 5, '202 tran hung dao, can tho', '2000-07-10', '5678');

insert into rooms (room_id, room_name, room_type, price_per_night, room_status)
values
(1, 'room 101', 'standard', 10, 'available'),
(2, 'room 202', 'deluxe', 5, 'occupied'),
(3, 'room 303', 'suite', 50, 'available'),
(4, 'room 104', 'standard', 0, 'occupied'),
(5, 'room 205', 'deluxe', 20, 'maintenance');

insert into bookings (booking_id, customer_id, check_in, check_out, total_cost, booking_status)
values
(1001, 1, '2023-11-15 10:30:00', '2023-11-18 12:00:00', 35500000, 'completed'),
(1002, 2, '2023-12-01 14:20:00', '2023-12-04 12:00:00', 28000000, 'completed'),
(1003, 1, '2024-01-10 09:15:00', '2024-01-11 12:00:00', 500000, 'pending'),
(1004, 3, '2023-05-20 16:45:00', '2023-05-22 12:00:00', 7000000, 'cancelled'),
(1005, 4, '2024-01-18 11:00:00', '2024-01-20 12:00:00', 1200000, 'completed');

insert into room_logs (log_id, room_id, action_type, change_reason,created_at)
values
(1, 1, 'check-in', 'guest checked in', '2023-10-01 08:00:00'),
(2, 1, 'check-out', 'guest checked out', '2023-11-15 12:00:00'),
(3, 4, 'maintenance', 'room reported as damaged', '2023-11-20 09:30:00'),
(4, 2, 'check-in', 'new guest arrival', '2023-11-25 14:00:00'),
(5, 3, 'maintenance', 'schedule maintenance', '2023-12-01 10:15:00');

-- cộng thêm 200 điểm cho khách có email đuôi @gmail
update customers
set loyalty_points = loyalty_points + 200
where email like '%@gmail.com';

-- xóa các log trước ngày 10/11/2023
delete from room_logs
where created_at < '2023-11-10';

-- Phần 2
-- câu 1
select room_name, price_per_night, room_status
from rooms
where price_per_night > 1000000
   or room_status = 'maintenance'
   or room_type = 'suite';

-- câu 2
select full_name, email
from customers
where email like '%@gmail.com'
  and loyalty_points between 50 and 300;

-- câu 3
select *
from bookings
order by total_cost desc
limit 3 offset 1;

-- Phần 3
-- câu 1
select 
    c.full_name,
    cp.citizen_id,
    b.booking_id,
    b.check_in,
    b.total_cost
from customers c
join customer_profiles cp
    on c.customer_id = cp.customer_id
join bookings b
    on c.customer_id = b.customer_id;

-- câu 2
select c.customer_id, c.full_name, sum(b.total_cost) as total_spending
from customers c join bookings b on c.customer_id = b.customer_id
where b.booking_status = 'completed'
group by c.customer_id, c.full_name
having sum(b.total_cost) > 20000000;

-- Phần 4
-- câu 1
create index idx_booking_status_date on bookings (booking_status, created_at);

-- câu 2
create view vw_guest_booking_stats as
select
    c.full_name as guest_name,
    count(b.booking_id) as total_bookings,
    sum(b.total_cost) as total_payment
from customers c join bookings b on c.customer_id = b.customer_id
where b.booking_status != 'cancelled'
group by c.customer_id, c.full_name;

-- Phần 5
delimiter //
-- lấy tất cả phòng
create procedure get_all_rooms()
begin
    select * from rooms;
end //

-- lấy phòng theo mã phòng
create procedure get_room_by_id(
    in p_room_id int
)
begin
    select *
    from rooms
    where room_id = p_room_id;
end //

-- thêm mới phòng
create procedure insert_room(
    in p_room_name varchar(100),
    in p_room_type varchar(20),
    in p_price decimal(10,2),
    in p_status varchar(20)
)
begin
    insert into rooms (room_name, room_type, price_per_night, room_status)
    values (p_room_name, p_room_type, p_price, p_status);
end //

-- cập nhật thông tin phòng
create procedure update_room(
    in p_room_id int,
    in p_room_name varchar(100),
    in p_room_type varchar(20),
    in p_price decimal(10,2),
    in p_status varchar(20)
)
begin
    update rooms
    set
        room_name = p_room_name,
        room_type = p_room_type,
        price_per_night = p_price,
        room_status = p_status
    where room_id = p_room_id;
end //

-- xóa phòng
create procedure delete_room(
    in p_room_id int
)
begin
    declare booking_count int;
    -- kiểm tra phòng có booking hay không
    select count(*)
    into booking_count
    from room_logs
    where room_id = p_room_id;

    if booking_count > 0 then
        select 'khong the xoa phong nay' as message;
    else
        delete from rooms
        where room_id = p_room_id;
        select 'xoa phong thanh cong' as message;
    end if;
end //

-- procedure kiểm tra trạng thái phòng
create procedure sp_get_room_status(
    in p_room_id int
)
begin
    declare v_status varchar(20);
    select room_status
    into v_status
    from rooms
    where room_id = p_room_id;

    if v_status = 'available' then select 'phong trong' as message;
    elseif v_status = 'occupied' then select 'dang co khach' as message;
	elseif v_status = 'maintenance' then select 'bao tri' as message;
    else
        select 'khong tim thay phong' as message;
    end if;
end //

delimiter ;