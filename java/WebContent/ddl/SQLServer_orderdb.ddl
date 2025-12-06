CREATE DATABASE orders;
go

USE orders;
go

IF OBJECT_ID('review', 'U') IS NOT NULL DROP TABLE review;
IF OBJECT_ID('shipment', 'U') IS NOT NULL DROP TABLE shipment;
IF OBJECT_ID('productinventory', 'U') IS NOT NULL DROP TABLE productinventory;
IF OBJECT_ID('warehouse', 'U') IS NOT NULL DROP TABLE warehouse;
IF OBJECT_ID('orderproduct', 'U') IS NOT NULL DROP TABLE orderproduct;
IF OBJECT_ID('incart', 'U') IS NOT NULL DROP TABLE incart;
IF OBJECT_ID('product', 'U') IS NOT NULL DROP TABLE product;
IF OBJECT_ID('category', 'U') IS NOT NULL DROP TABLE category;
IF OBJECT_ID('ordersummary', 'U') IS NOT NULL DROP TABLE ordersummary;
IF OBJECT_ID('paymentmethod', 'U') IS NOT NULL DROP TABLE paymentmethod;
IF OBJECT_ID('customer', 'U') IS NOT NULL DROP TABLE customer;



CREATE TABLE customer (
    customerId          INT IDENTITY,
    firstName           VARCHAR(40),
    lastName            VARCHAR(40),
    email               VARCHAR(50),
    phonenum            VARCHAR(20),
    address             VARCHAR(50),
    city                VARCHAR(40),
    state               VARCHAR(20),
    postalCode          VARCHAR(20),
    country             VARCHAR(40),
    userid              VARCHAR(20),
    password            VARCHAR(30),
    isAdmin             BIT NOT NULL DEFAULT 0,
    PRIMARY KEY (customerId)
);

CREATE TABLE paymentmethod (
    paymentMethodId     INT IDENTITY,
    paymentType         VARCHAR(20),
    paymentNumber       VARCHAR(30),
    paymentExpiryDate   DATE,
    customerId          INT,
    PRIMARY KEY (paymentMethodId),
    FOREIGN KEY (customerId) REFERENCES customer(customerid)
        ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE ordersummary (
    orderId             INT IDENTITY,
    orderDate           DATETIME,
    totalAmount         DECIMAL(10,2),
    shiptoAddress       VARCHAR(50),
    shiptoCity          VARCHAR(40),
    shiptoState         VARCHAR(20),
    shiptoPostalCode    VARCHAR(20),
    shiptoCountry       VARCHAR(40),
    customerId          INT,
    PRIMARY KEY (orderId),
    FOREIGN KEY (customerId) REFERENCES customer(customerid)
        ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE category (
    categoryId          INT IDENTITY,
    categoryName        VARCHAR(50),    
    PRIMARY KEY (categoryId)
);

CREATE TABLE product (
    productId           INT IDENTITY,
    productName         VARCHAR(40),
    productPrice        DECIMAL(10,2),
    productImageURL     VARCHAR(100),
    productImage        VARBINARY(MAX),
    productDesc         VARCHAR(1000),
    categoryId          INT,
    PRIMARY KEY (productId),
    FOREIGN KEY (categoryId) REFERENCES category(categoryId)
);

CREATE TABLE orderproduct (
    orderId             INT,
    productId           INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (orderId, productId),
    FOREIGN KEY (orderId) REFERENCES ordersummary(orderId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE incart (
    orderId             INT,
    productId           INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (orderId, productId),
    FOREIGN KEY (orderId) REFERENCES ordersummary(orderId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE warehouse (
    warehouseId         INT IDENTITY,
    warehouseName       VARCHAR(30),    
    PRIMARY KEY (warehouseId)
);

CREATE TABLE shipment (
    shipmentId          INT IDENTITY,
    shipmentDate        DATETIME,   
    shipmentDesc        VARCHAR(100),   
    warehouseId         INT, 
    PRIMARY KEY (shipmentId),
    FOREIGN KEY (warehouseId) REFERENCES warehouse(warehouseId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE productinventory ( 
    productId           INT,
    warehouseId         INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (productId, warehouseId),   
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (warehouseId) REFERENCES warehouse(warehouseId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE review (
    reviewId            INT IDENTITY,
    reviewRating        INT,
    reviewDate          DATETIME,   
    customerId          INT,
    productId           INT,
    reviewComment       VARCHAR(1000),          
    PRIMARY KEY (reviewId),
    FOREIGN KEY (customerId) REFERENCES customer(customerId)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE CASCADE
);

INSERT INTO category(categoryName) VALUES ('New World Terrestrial');
INSERT INTO category(categoryName) VALUES ('New World Arboreal'); 
INSERT INTO category(categoryName) VALUES ('Old World Terrestrial');
INSERT INTO category(categoryName) VALUES ('Old World Arboreal');

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Aphonopelma bicoloratum', categoryId,
       'Captive-bred sling approx. 0.25 inch', 75.00
FROM category WHERE categoryName = 'New World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Aphonopelma seemanni', categoryId,
       'Juvenile approx. 0.5 inch', 35.00
FROM category WHERE categoryName = 'New World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Brachypelma boehmei', categoryId,
       'Juvenile approx. 1.5 inch', 45.00
FROM category WHERE categoryName = 'New World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Grammostola pulchra', categoryId,
       'Juvenile approx. 0.5 inch', 95.00
FROM category WHERE categoryName = 'New World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Lasiodora parahybana', categoryId,
       'Sling approx. 0.25 inch', 25.00
FROM category WHERE categoryName = 'New World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Tliltocatl vagans', categoryId,
       'Juvenile approx. 1 inch', 25.00
FROM category WHERE categoryName = 'New World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Avicularia avicularia Guyana', categoryId,
       'Arboreal sling about 0.5 inch', 45.00
FROM category WHERE categoryName = 'New World Arboreal';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Caribena versicolor', categoryId,
       'Arboreal sling approx. 0.5 inch', 55.00
FROM category WHERE categoryName = 'New World Arboreal';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Chromatopelma cyaneopubescens', categoryId,
       'Small sling approx. 0.5 inch', 55.00
FROM category WHERE categoryName = 'New World Arboreal';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Harpactira pulchripes', categoryId,
       'Juvenile approx. 1 inch', 75.00
FROM category WHERE categoryName = 'Old World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Monocentropus balfouri', categoryId,
       'Adult female approx. 2.5 inch', 200.00
FROM category WHERE categoryName = 'Old World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Theraphosa blondi', categoryId,
       'Juvenile approx. 1.5 inch', 150.00
FROM category WHERE categoryName = 'Old World Terrestrial';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Amazonius germani', categoryId,
       'Small sling around 0.5 inch', 35.00
FROM category WHERE categoryName = 'Old World Arboreal';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Poecilotheria metallica', categoryId,
       'Sling approx. 1.25 inch', 125.00
FROM category WHERE categoryName = 'Old World Arboreal';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Birupes simoroxigorum', categoryId,
       'Juvenile approx. 0.75 inch', 85.00
FROM category WHERE categoryName = 'Old World Arboreal';

INSERT INTO product(productName, categoryId, productDesc, productPrice)
SELECT 'Acanthoscurria geniculata', categoryId,
       'Juvenile approximately 0.75 inch', 35.00
FROM category WHERE categoryName = 'Old World Arboreal';


INSERT INTO warehouse(warehouseName) VALUES ('Main warehouse');

INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (1, 1, 12, 75.00);  -- Aphonopelma bicoloratum
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (2, 1, 20, 35.00);  -- Aphonopelma seemanni
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (3, 1, 8, 45.00);   -- Brachypelma boehmei
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (4, 1, 5, 95.00);   -- Grammostola pulchra
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (5, 1, 25, 25.00);  -- Lasiodora parahybana
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (6, 1, 18, 25.00);  -- Tliltocatl vagans

INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (7, 1, 10, 45.00);  -- Avicularia avicularia Guyana
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (8, 1, 15, 55.00);  -- Caribena versicolor
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (9, 1, 12, 55.00);  -- Chromatopelma cyaneopubescens

INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (10, 1, 6, 75.00);  -- Harpactira pulchripes
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (11, 1, 2, 200.00); -- Monocentropus balfouri
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (12, 1, 4, 150.00); -- Theraphosa blondi

INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (13, 1, 15, 35.00); -- Amazonius germani
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (14, 1, 7, 125.00); -- Poecilotheria metallica
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (15, 1, 10, 85.00); -- Birupes simoroxigorum
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (16, 1, 12, 35.00); -- Acanthoscurria geniculata


INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, isAdmin) VALUES ('Arnold', 'Anderson', 'a.anderson@gmail.com', '204-111-2222', '103 AnyWhere Street', 'Winnipeg', 'MB', 'R3X 45T', 'Canada', 'arnold' , '304Arnold!', '1');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, isAdmin) VALUES ('Bobby', 'Brown', 'bobby.brown@hotmail.ca', '572-342-8911', '222 Bush Avenue', 'Boston', 'MA', '22222', 'United States', 'bobby' , '304Bobby!', '0');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, isAdmin) VALUES ('Candace', 'Cole', 'cole@charity.org', '333-444-5555', '333 Central Crescent', 'Chicago', 'IL', '33333', 'United States', 'candace' , '304Candace!', '0');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, isAdmin) VALUES ('Darren', 'Doe', 'oe@doe.com', '250-807-2222', '444 Dover Lane', 'Kelowna', 'BC', 'V1V 2X9', 'Canada', 'darren' , '304Darren!', '0');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, isAdmin) VALUES ('Elizabeth', 'Elliott', 'engel@uiowa.edu', '555-666-7777', '555 Everwood Street', 'Iowa City', 'IA', '52241', 'United States', 'beth' , '304Beth!', '0');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, isAdmin) VALUES ('Tester', 'John', 'test@gmail.com', '555-777-8888', '304 Test Street', '304 City', 'BC', 'V6X3Z1', 'Canada', 'test' , '304Test!', '1');

-- Order 1 can be shipped as have enough inventory
DECLARE @orderId int
INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (1, '2019-10-15 10:25:55', 91.70)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 1, 1, 18)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 5, 2, 21.35)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 10, 1, 31);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (2, '2019-10-16 18:00:00', 106.75)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 5, 5, 21.35);

-- Order 3 cannot be shipped as do not have enough inventory for item 7
INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (3, '2019-10-15 3:30:22', 140)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 6, 2, 25)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 7, 3, 30);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (2, '2019-10-17 05:45:11', 327.85)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 3, 4, 10)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 8, 3, 40)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 13, 3, 23.25)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 28, 2, 21.05)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 29, 4, 14);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (5, '2019-10-15 10:25:55', 277.40)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 5, 4, 21.35)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 19, 2, 81)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 20, 3, 10);

-- New SQL DDL for lab 8
UPDATE product SET productImageURL = 'img/Acanthoscurria_geniculata.jpg'
WHERE productName = 'Acanthoscurria geniculata';

UPDATE product SET productImageURL = 'img/Amazonius_germani.jpg'
WHERE productName = 'Amazonius germani';

UPDATE product SET productImageURL = 'img/Aphonopelma_bicoloratum.jpg'
WHERE productName = 'Aphonopelma bicoloratum';

UPDATE product SET productImageURL = 'img/Aphonopelma_seemanni.jpg'
WHERE productName = 'Aphonopelma seemanni';

UPDATE product SET productImageURL = 'img/Avicularia_avicularia_guayana.jpg'
WHERE productName = 'Avicularia avicularia Guyana';

UPDATE product SET productImageURL = 'img/Birupes_simoroxigorum.jpg'
WHERE productName = 'Birupes simoroxigorum';

UPDATE product SET productImageURL = 'img/Brachypelma_boehmei.jpg'
WHERE productName = 'Brachypelma boehmei';

UPDATE product SET productImageURL = 'img/Caribena_versicolor.jpg'
WHERE productName = 'Caribena versicolor';

UPDATE product SET productImageURL = 'img/Chromatopelma_cyaneopubescens.jpg'
WHERE productName = 'Chromatopelma cyaneopubescens';

UPDATE product SET productImageURL = 'img/Grammostola_pulchra.jpg'
WHERE productName = 'Grammostola pulchra';

UPDATE product SET productImageURL = 'img/Harpactira_pulchripes.jpg'
WHERE productName = 'Harpactira pulchripes';

UPDATE product SET productImageURL = 'img/Lasiodora_parahybana.jpg'
WHERE productName = 'Lasiodora parahybana';

UPDATE product SET productImageURL = 'img/Monocentropus_balfouri.jpg'
WHERE productName = 'Monocentropus balfouri';

UPDATE product SET productImageURL = 'img/Poecilotheria_metallica.jpg'
WHERE productName = 'Poecilotheria metallica';

UPDATE product SET productImageURL = 'img/Theraphosa_blondi.jpg'
WHERE productName = 'Theraphosa blondi';

UPDATE product SET productImageURL = 'img/Tliltocatl_vagans.jpg'
WHERE productName = 'Tliltocatl vagans';