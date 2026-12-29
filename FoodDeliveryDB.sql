CREATE DATABASE food_delivery_management_system;

USE food_delivery_management_system;
USE food_delivery_management_system;

SHOW TABLES;
        
 CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    email VARCHAR(100) UNIQUE,
    address VARCHAR(200) NOT NULL
);

CREATE TABLE Restaurant (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15),
    address VARCHAR(200),
    rating DECIMAL(2,1)
);
CREATE TABLE Food_Item (
    food_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    food_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    food_category VARCHAR(50),
    food_status ENUM('Available','Unavailable')
        DEFAULT 'Available',
    FOREIGN KEY (restaurant_id)
        REFERENCES Restaurant(restaurant_id)
);
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    order_status ENUM(
        'Pending','Confirmed','Preparing',
        'Out for Delivery','Delivered','Cancelled'
    ) DEFAULT 'Pending',
    FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id),
    FOREIGN KEY (restaurant_id)
        REFERENCES Restaurant(restaurant_id)
);
CREATE TABLE Order_Item (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    food_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (food_id) REFERENCES Food_Item(food_id)
);
CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Cash','UPI','Card'),
    payment_status ENUM(
        'Pending','Paid','Failed','Refunded'
    ) DEFAULT 'Pending',
    payment_time DATETIME,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

#create delivery_partner and delivery
CREATE TABLE Delivery_Partner (
    partner_id INT AUTO_INCREMENT PRIMARY KEY,
    partner_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    vehicle_number VARCHAR(20)
);
CREATE TABLE Delivery (
    delivery_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    partner_id INT NOT NULL,
    assigned_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    delivery_time DATETIME,
    delivery_status ENUM(
        'Assigned','Picked Up','Delivered','Cancelled'
    ) DEFAULT 'Assigned',
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (partner_id)
        REFERENCES Delivery_Partner(partner_id)
);

#verify the Database Objects
SHOW TABLES;
DESC Customer;
DESC Restaurant;
DESC Food_Item;
DESC Orders;
DESC Order_Item;
DESC Payment;
DESC Delivery_Partner;
DESC Delivery;

#Data insertion
#customer
INSERT INTO Customer
(customer_name, phone_number, email, address)
VALUES
('Ananya','9876500001','ananya@gmail.com','Warangal'),
('Rahul','9876500002','rahul@gmail.com','Hanamkonda'),
('Priya','9876500003','priya@gmail.com','Kazipet');

#Restaurant
INSERT INTO Restaurant
(restaurant_name, phone_number, address, rating)
VALUES
('Spice Garden','9000000001','Warangal',4.3),
('Taste Hub','9000000002','Hanamkonda',4.1);

#food items
INSERT INTO Food_Item
(restaurant_id, food_name, price, food_category)
VALUES
(1,'Veg Biryani',150,'Main Course'),
(1,'Paneer Curry',180,'Main Course'),
(2,'Masala Dosa',80,'Breakfast'),
(2,'Idli',50,'Breakfast');

#delivery partners
INSERT INTO Delivery_Partner
(partner_name, phone_number, vehicle_number)
VALUES
('Kiran','9111111111','TS03AB1234'),
('Suresh','9222222222','TS03CD5678');

#orders
INSERT INTO Orders
(customer_id, restaurant_id, total_amount, order_status)
VALUES
(1,1,300.00,'Confirmed'),
(2,2,160.00,'Preparing'),
(3,1,180.00,'Pending');

#order items
INSERT INTO Order_Item (order_id, food_id, quantity, price)
VALUES
(1,1,2,150.00),
(2,3,2,80.00),
(3,2,1,180.00);

#payments
INSERT INTO Payment
(order_id, amount, payment_method, payment_status, payment_time)
VALUES
(1,300.00,'UPI','Paid',CURRENT_TIMESTAMP),
(2,160.00,'Card','Paid',CURRENT_TIMESTAMP),
(3,180.00,'Cash','Pending',NULL);

#deliveries
INSERT INTO Delivery (order_id, partner_id, delivery_status)
VALUES
(1,1,'Assigned'),
(2,2,'Picked Up');

#Verify Sample Records
SELECT * FROM Customer;

SELECT * FROM Restaurant;

SELECT * FROM Food_Item;

SELECT * FROM Orders;

SELECT * FROM Order_Item;

SELECT * FROM Payment;

SELECT * FROM Delivery_Partner;

SELECT * FROM Delivery;

#Bussiness Operations and Transactions
#5.1 Register a Customer
INSERT INTO Customer (customer_name, phone_number, email, address)
VALUES ('Arjun','9333333333','arjun@example.com','Warangal');
SET @business_customer_id = LAST_INSERT_ID();

#Add a Restaurant and Menu item
INSERT INTO Restaurant (restaurant_name, phone_number, address, rating)
VALUES ('Food Corner','9444444444','Warangal',4.0);

SET @business_restaurant_id = LAST_INSERT_ID();

INSERT INTO Food_Item
(restaurant_id, food_name, price, food_category, food_status)
VALUES
(@business_restaurant_id,'Gobi Manchurian',120.00,'Starter','Available');

SET @business_food_id = LAST_INSERT_ID();

#check Available menu items
SELECT food_id, food_name, price
FROM Food_Item
WHERE restaurant_id = @business_restaurant_id
  AND food_status = 'Available';
  
  #place an order safely
  START TRANSACTION;

INSERT INTO Orders
(customer_id, restaurant_id, total_amount, order_status)
VALUES
(@business_customer_id,@business_restaurant_id,120.00,'Pending');

SET @business_order_id = LAST_INSERT_ID();

INSERT INTO Order_Item (order_id, food_id, quantity, price)
VALUES (@business_order_id,@business_food_id,1,120.00);

COMMIT;

#update an order and record a payment
UPDATE Orders
SET order_status = 'Preparing'
WHERE order_id = @business_order_id;

INSERT INTO Payment
(order_id, amount, payment_method, payment_status, payment_time)
VALUES
(@business_order_id,120.00,'UPI','Paid',CURRENT_TIMESTAMP);

SELECT @business_order_id;
SELECT * FROM Orders ORDER BY order_id
DESC LIMIT 5;

#assign a delivery partner and track delivery
INSERT INTO Delivery (order_id, partner_id, delivery_status)
VALUES (@business_order_id,1,'Assigned');

UPDATE Delivery
SET delivery_status = 'Picked Up'
WHERE order_id = @business_order_id;

UPDATE Delivery
SET delivery_status = 'Delivered',
    delivery_time = CURRENT_TIMESTAMP
WHERE order_id = @business_order_id;

UPDATE Orders
SET order_status = 'Delivered'
WHERE order_id = @business_order_id;

#update food availability
UPDATE Food_Item
SET food_status = 'Unavailable'
WHERE food_id = @business_food_id;

#Basic SQL Queries
SELECT * FROM Customer;
SELECT * FROM Restaurant;
SELECT food_name, price
FROM Food_Item
WHERE food_status = 'Available';
SELECT order_id, order_date, total_amount, order_status
FROM Orders;
SELECT * FROM Orders
WHERE customer_id = 1;
SELECT * FROM Orders
WHERE total_amount > 200;
SELECT order_status, COUNT(*) AS total_orders
FROM Orders
GROUP BY order_status;SELECT SUM(amount) AS total_revenue
FROM Payment
WHERE payment_status = 'Paid';
SELECT * FROM Payment
WHERE payment_status = 'Pending';
SELECT food_name, price
FROM Food_Item
ORDER BY price DESC;
SELECT restaurant_id, COUNT(*) AS menu_count
FROM Food_Item
GROUP BY restaurant_id;
SELECT order_id, partner_id, delivery_status
FROM Delivery;

#Join Queries
#customer and orders
SELECT c.customer_name, o.order_id, o.order_date,
       o.total_amount, o.order_status
FROM Customer c
INNER JOIN Orders o ON c.customer_id = o.customer_id;

#Restaurant and menu items
SELECT r.restaurant_name, f.food_name, f.price, f.food_status
FROM Restaurant r
INNER JOIN Food_Item f ON r.restaurant_id = f.restaurant_id;

#orders and orderitems
SELECT o.order_id, f.food_name, oi.quantity, oi.price
FROM Orders o
JOIN Order_Item oi ON o.order_id = oi.order_id
JOIN Food_Item f ON oi.food_id = f.food_id;

#orders and payments
SELECT o.order_id, o.total_amount, p.amount,
       p.payment_method, p.payment_status
FROM Orders o
LEFT JOIN Payment p ON o.order_id = p.order_id;

#delivery partner and delivey
SELECT dp.partner_name, dp.phone_number, d.order_id,
       d.delivery_status, d.assigned_time
FROM Delivery_Partner dp
JOIN Delivery d ON dp.partner_id = d.partner_id;

#complete order summary
SELECT c.customer_name, r.restaurant_name, o.order_id,
       o.total_amount, o.order_status, p.payment_status,
       d.delivery_status
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
JOIN Restaurant r ON o.restaurant_id = r.restaurant_id
LEFT JOIN Payment p ON o.order_id = p.order_id
LEFT JOIN Delivery d ON o.order_id = d.order_id;

#customers without orders
SELECT c.customer_id, c.customer_name
FROM Customer c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

#food items and restaurant names
SELECT f.food_name, f.price, r.restaurant_name
FROM Food_Item f
JOIN Restaurant r ON f.restaurant_id = r.restaurant_id
ORDER BY r.restaurant_name, f.food_name;

#views
#customer order details
CREATE OR REPLACE VIEW Customer_Order_View AS
SELECT c.customer_id, c.customer_name, c.phone_number,
       o.order_id, o.order_date, o.total_amount, o.order_status
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id;

SELECT * FROM Customer_Order_View;

#restarant menu
CREATE OR REPLACE VIEW Restaurant_Menu_View AS
SELECT r.restaurant_name, f.food_id, f.food_name,
       f.food_category, f.price, f.food_status
FROM Restaurant r
JOIN Food_Item f ON r.restaurant_id = f.restaurant_id;

SELECT * FROM Restaurant_Menu_View;

#payment&delivery summary
CREATE OR REPLACE VIEW Order_Tracking_View AS
SELECT o.order_id, c.customer_name, o.order_status,
       p.payment_status, d.delivery_status, d.delivery_time
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
LEFT JOIN Payment p ON o.order_id = p.order_id
LEFT JOIN Delivery d ON o.order_id = d.order_id;

SELECT * FROM Order_Tracking_View;

#stored procedures
DROP PROCEDURE IF EXISTS GetCustomerOrders;
DROP PROCEDURE IF EXISTS GetOrderCount;
DROP PROCEDURE IF EXISTS UpdateOrderStatus;

#get orders for a customer(in)
DELIMITER //

CREATE PROCEDURE GetCustomerOrders(IN p_customer_id INT)
BEGIN
    SELECT order_id, order_date, total_amount, order_status
    FROM Orders
    WHERE customer_id = p_customer_id
    ORDER BY order_date DESC;
END //

#count orders(out)

DELIMITER //

CREATE PROCEDURE GetOrderCount(OUT p_total INT)
BEGIN
    SELECT COUNT(*) INTO p_total
    FROM Orders;
END //
DELIMITER ;

CALL GetOrderCount(@total);
SELECT @total AS total_orders;

#updated order status(in)
CREATE PROCEDURE UpdateOrderStatus(
    IN p_order_id INT,
    IN p_new_status VARCHAR(30)
)
BEGIN
    UPDATE Orders
    SET order_status = p_new_status
    WHERE order_id = p_order_id;
END //

DELIMITER ;

-- Test stored procedures
CALL GetCustomerOrders(1);

CALL GetOrderCount(@total);
SELECT @total AS total_orders;

CALL UpdateOrderStatus(1,'Preparing');
SELECT * FROM Orders WHERE order_id = 1;

#Triggers -Three Examples

DELIMITER //

-- Trigger 1: Reject order items for unavailable food
CREATE TRIGGER ValidateFoodBeforeOrderItem
BEFORE INSERT ON Order_Item
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT food_status INTO v_status
    FROM Food_Item
    WHERE food_id = NEW.food_id;

    IF v_status IS NULL OR v_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Food item is not available';
    END IF;
END //

-- Trigger 2: Validate order item price and quantity
CREATE TRIGGER ValidateOrderItemValues
BEFORE INSERT ON Order_Item
FOR EACH ROW
BEGIN
    IF NEW.quantity <= 0 OR NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity and price must be greater than zero';
    END IF;
END //

-- Trigger 3: Automatically set delivery time when delivered
CREATE TRIGGER SetDeliveryTime
BEFORE UPDATE ON Delivery
FOR EACH ROW
BEGIN
    IF NEW.delivery_status = 'Delivered'
       AND OLD.delivery_status <> 'Delivered'
       AND NEW.delivery_time IS NULL THEN
        SET NEW.delivery_time = CURRENT_TIMESTAMP;
    END IF;
END //

DELIMITER ;

#Testing and Validation

-- 11.1 Schema validation
SHOW TABLES;
SHOW CREATE TABLE Orders;
SHOW CREATE TABLE Order_Item;

-- 11.2 Referential integrity: both queries should return no rows
SELECT o.order_id
FROM Orders o
LEFT JOIN Customer c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT oi.order_item_id
FROM Order_Item oi
LEFT JOIN Food_Item f ON oi.food_id = f.food_id
WHERE f.food_id IS NULL;

-- 11.4 Useful maintenance queries
-- Orders without payment records
SELECT o.order_id
FROM Orders o
LEFT JOIN Payment p ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;

-- Deliveries not yet complete
SELECT * FROM Delivery
WHERE delivery_status IN ('Assigned','Picked Up');

-- Final overview of all records
SELECT * FROM Customer;
SELECT * FROM Restaurant;
SELECT * FROM Food_Item;
SELECT * FROM Orders;
SELECT * FROM Order_Item;
SELECT * FROM Payment;
SELECT * FROM Delivery_Partner;
SELECT * FROM Delivery;
