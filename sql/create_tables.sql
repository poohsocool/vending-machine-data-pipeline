-- Dimension: Product

CREATE TABLE dim_product (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    product_name VARCHAR(255),
    category VARCHAR(100),
    price DECIMAL(10,2)
);


-- Dimension: Channel

CREATE TABLE dim_channel (
    channel_id INT IDENTITY(1,1) PRIMARY KEY,
    channel_name VARCHAR(100)   -- e.g. Member, Non-member, App, Walk-in
);


-- Dimension: Member

CREATE TABLE dim_member (
    customer_id INT PRIMARY KEY,
    member_tier VARCHAR(50),    -- e.g. Silver, Gold, Platinum
    signup_date DATE
);


-- Fact Table: Sales

CREATE TABLE fact_sales (
    sale_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    product_id INT,
    channel_id INT,
    customer_id INT,
    quantity INT,
    sale_amount DECIMAL(10,2),
    transaction_date DATE,

    -- Foreign Keys (logical reference)
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
    FOREIGN KEY (channel_id) REFERENCES dim_channel(channel_id),
    FOREIGN KEY (customer_id) REFERENCES dim_member(customer_id)
);