-- Бос qalam_market деректер базасына қосылып орындаңыз.
CREATE TABLE customer_segments (
    segment_id INT PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL,
    priority INT NOT NULL CHECK(priority > 0),
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE registration_sources (
    source_id INT PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    channel_type TEXT NOT NULL,
    description TEXT NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL,
    created_on DATE NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    source_id INT NOT NULL REFERENCES registration_sources,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    registered_on DATE NOT NULL,
    marketing_opt_in BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE customer_addresses (
    address_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers,
    city TEXT NOT NULL,
    street TEXT NOT NULL,
    postal_code TEXT NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE(address_id, customer_id)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    category_id INT NOT NULL REFERENCES categories,
    sku TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    price NUMERIC(12,2) NOT NULL CHECK(price > 0),
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE discounts (
    discount_id INT PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    percent_off INT NOT NULL CHECK(percent_off BETWEEN 1 AND 100),
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    CHECK(starts_on <= ends_on)
);

CREATE TABLE coupons (
    coupon_id INT PRIMARY KEY,
    discount_id INT NOT NULL REFERENCES discounts,
    code TEXT NOT NULL UNIQUE,
    issued_on DATE NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers,
    address_id INT NOT NULL,
    coupon_id INT REFERENCES coupons,
    ordered_on DATE NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('paid','cancelled')),
    FOREIGN KEY(address_id, customer_id) REFERENCES customer_addresses(address_id, customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders,
    product_id INT NOT NULL REFERENCES products,
    quantity INT NOT NULL CHECK(quantity > 0),
    unit_price NUMERIC(12,2) NOT NULL CHECK(unit_price > 0),
    unit_discount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK(unit_discount >= 0 AND unit_discount <= unit_price),
    UNIQUE(order_id,product_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE REFERENCES orders,
    paid_on DATE NOT NULL,
    method TEXT NOT NULL CHECK(method IN ('card','qr','bank')),
    amount NUMERIC(12,2) NOT NULL CHECK(amount > 0)
);

CREATE TABLE reviews (
    review_id INT PRIMARY KEY,
    item_id INT NOT NULL UNIQUE REFERENCES order_items,
    rating INT NOT NULL CHECK(rating BETWEEN 1 AND 5),
    comment TEXT NOT NULL,
    reviewed_on DATE NOT NULL
);

CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE REFERENCES orders,
    requested_on DATE NOT NULL,
    reason TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('approved','pending'))
);

CREATE TABLE return_items (
    return_item_id INT PRIMARY KEY,
    return_id INT NOT NULL REFERENCES returns,
    item_id INT NOT NULL REFERENCES order_items,
    quantity INT NOT NULL CHECK(quantity > 0),
    refund_amount NUMERIC(12,2) NOT NULL CHECK(refund_amount >= 0),
    UNIQUE(return_id,item_id)
);

CREATE TABLE customer_activity (
    activity_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers,
    product_id INT REFERENCES products,
    activity_on DATE NOT NULL,
    event_type TEXT NOT NULL CHECK(event_type IN ('visit','view','cart'))
);
