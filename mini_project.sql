create database mini_project;
use mini_project;

create table customers(
	customer_id int primary key auto_increment,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(10) not null unique
);

create table categories(
	category_id int primary key auto_increment,
    category_name varchar(255)  not null unique
);
create table products(
	product_id int primary key auto_increment,
    product_name varchar(255) not null unique,
    price decimal(10,2) not null check(price > 0),
    category_id int not null,
    foreign key(category_id) references categories(category_id)
);

create table orders(
	order_id int primary key auto_increment,
    customer_id int not null,
    order_date datetime default current_timestamp,
    status enum('Pending','Completed','Cancel') default 'Pending',
    foreign key(customer_id) references customers(customer_id)
);

create table order_items(
	order_item_id int primary key auto_increment,
	order_id int,
    product_id int,
    quantity int not null check(quantity > 0),
    foreign key(order_id) references orders(order_id),
    foreign key(product_id) references products(product_id)
);

insert into customers (customer_name, email, phone) values
('Nguyễn Văn An', 'an@gmail.com', '0901111111'),
('Trần Thị Bình', 'binh@gmail.com', '0902222222'),
('Lê Văn Chi', 'chi@gmail.com', '0903333333'),
('Phạm Thị Dung', 'dung@gmail.com', '0904444444'),
('Hoàng Văn Em', 'em@gmail.com', '0905555555'),
('Vũ Thị Hoa', 'hoa@gmail.com', '0906666666'),
('Đỗ Văn Long', 'long@gmail.com', '0907777777');

insert into categories (category_name) values
('Điện thoại'),
('Laptop'),
('Phụ kiện');

insert into products (product_name, price, category_id) values
('iPhone 15', 25000000, 1),
('Samsung S24', 22000000, 1),
('Laptop Dell Inspiron', 15000000, 2),
('MacBook Air M2', 28000000, 2),
('Chuột Logitech', 350000, 3),
('Bàn phím cơ', 2200000, 3),
('Tai nghe Sony', 1800000, 3);

insert into orders (customer_id, status) values
(1, 'Completed'),
(1, 'Pending'),
(2, 'Completed'),
(3, 'Cancel'),
(4, 'Completed'),
(5, 'Pending');

insert into order_items (order_id, product_id, quantity) values
(1, 1, 1),
(1, 5, 2),
(2, 3, 1),
(3, 4, 1),
(3, 6, 1),
(5, 2, 1),
(5, 7, 2);

-- Lấy danh sách tất cả danh mục sản phẩm trong hệ thống
select * from categories;

-- Lấy danh sách đơn hàng có trạng thái là COMPLETED
select * from orders
where status = 'Completed';

-- Lấy danh sách sản phẩm và sắp xếp theo giá giảm dần
select * from products
order by price desc;

-- Lấy 5 sản phẩm có giá cao nhất, bỏ qua 2 sản phẩm đầu tiên
select * from products
order by price desc
limit 5 offset 2;

-- Lấy danh sách sản phẩm kèm tên danh mục
select p.product_name, p.price, c.category_name
from products p
join categories c on p.category_id = c.category_id;

-- Lấy danh sách đơn hàng gồm:
-- order_id
-- order_date
-- customer_name
-- status
select
    o.order_id,
    o.order_date,
    c.customer_name,
    o.status
from orders o
join customers c on o.customer_id = c.customer_id;

-- Tính tổng số lượng sản phẩm trong từng đơn hàng
select 
    o.order_id,
    sum(oi.quantity) as total_quantity
from orders o
join order_items oi on o.order_id = oi.order_id
group by o.order_id;

-- Thống kê số đơn hàng của mỗi khách hàng
select 
    c.customer_name,
    count(o.order_id) as total_orders
from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id;

-- Lấy danh sách khách hàng có tổng số đơn hàng ≥ 2
select 
    c.customer_name,
    count(o.order_id) as total_orders
from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id
having count(o.order_id) >= 2;

-- Thống kê giá trung bình, thấp nhất và cao nhất của sản phẩm theo danh mục
select 
    c.category_name,
    round(avg(p.price), 1) AS avg_price,
    min(p.price) as min_price,
    max(p.price) as max_price
from categories c
join products p on c.category_id = p.category_id
group by c.category_id;



-- Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm
select * from products
where price > (
    select avg(price)
    from products
);

-- Lấy danh sách khách hàng đã từng đặt ít nhất một đơn hàng
select * from customers
where customer_id in (
    select distinct customer_id
    from orders
);

-- Lấy đơn hàng có tổng số lượng sản phẩm lớn nhất
select order_id, sum(quantity) as total_quantity
from order_items
group by order_id
having sum(quantity) = (
    select max(total_qty)
    from (
        select sum(quantity) as total_qty
        from order_items
        group by order_id
    ) as temp
);

-- Lấy tên khách hàng đã mua sản phẩm thuộc danh mục có giá trung bình cao nhất
select distinct c.customer_name
from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
where p.category_id = (
    select category_id
    from products
    group by category_id
    order by avg(price) desc
    limit 1
);

-- Từ bảng tạm (subquery), thống kê tổng số lượng sản phẩm đã mua của từng khách hàng
select 
    c.customer_name,
    sum(t.total_quantity) as total_products
from customers c
join (
    select 
        o.customer_id,
        sum(oi.quantity) as total_quantity
    from orders o
    join order_items oi on o.order_id = oi.order_id
    group by o.customer_id
) t on c.customer_id = t.customer_id
group by c.customer_id;

-- Lấy sản phẩm có giá cao nhất
select * from products
where price = (
    select max(price)
    from products
);

