CREATE DATABASE IF NOT EXISTS hotel_demo;

USE hotel_demo;

DROP TABLE IF EXISTS rooms;

CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    hotel_id INT,
    room_name VARCHAR(100),
    price_per_night DECIMAL(10,2)
);

INSERT INTO rooms (hotel_id, room_name, price_per_night)
VALUES
(1, 'Standard A', 500000),
(1, 'VIP Ocean', 1200000),
(1, 'Economy', 300000),
(2, 'Deluxe City', 800000),
(2, 'Mini Room', 400000),
(3, 'Luxury Suite', 2000000),
(3, 'Basic Room', 600000);

/*

LỖI ONLY_FULL_GROUP_BY

SELECT hotel_id,
       room_name,
       MIN(price_per_night)
FROM rooms
GROUP BY hotel_id;

*/

/*

NGUYÊN NHÂN

GROUP BY hotel_id

=> dữ liệu được gom theo hotel_id

Nhưng room_name không nằm trong:
- GROUP BY
- aggregate function

Database không biết:
mỗi hotel_id sẽ lấy room_name nào

Ví dụ:

hotel_id = 1 có:

Standard A
VIP Ocean
Economy

=> Có nhiều room_name khác nhau

Trong khi:

MIN(price_per_night)

chỉ trả về:
300000

=> room_name không xác định

MySQL Strict Mode bật:
ONLY_FULL_GROUP_BY

=> Database từ chối truy vấn

*/

/*

EXECUTION ORDER

1. FROM
2. GROUP BY
3. SELECT

Sau GROUP BY:

hotel_id trở thành 1 nhóm dữ liệu

Nhưng room_name không còn là giá trị duy nhất

=> vi phạm quy tắc GROUP BY

*/

/*

CÂU SQL ĐÚNG

Yêu cầu:
lấy hotel_id và giá phòng rẻ nhất

*/

SELECT hotel_id,
       MIN(price_per_night) AS cheapest_price
FROM rooms
GROUP BY hotel_id;

/*

KẾT QUẢ

hotel_id   cheapest_price

1          300000
2          400000
3          600000

*/

/*

NẾU MUỐN HIỂN THỊ room_name CHÍNH XÁC

PHẢI DÙNG SUBQUERY hoặc JOIN

*/

SELECT r.hotel_id,
       r.room_name,
       r.price_per_night
FROM rooms r
JOIN (
    SELECT hotel_id,
           MIN(price_per_night) AS cheapest_price
    FROM rooms
    GROUP BY hotel_id
) cheapest
ON r.hotel_id = cheapest.hotel_id
AND r.price_per_night = cheapest.cheapest_price;

/*

KẾT QUẢ

1   Economy      300000
2   Mini Room    400000
3   Basic Room   600000

*/

/*

QUY TẮC VÀNG

Trong SELECT:

- hoặc nằm trong GROUP BY
- hoặc phải dùng aggregate function

Nếu không:
=> vi phạm ONLY_FULL_GROUP_BY

*/