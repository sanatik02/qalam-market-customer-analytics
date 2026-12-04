-- Енгізілген деректерге қосымша шектеулер.
ALTER TABLE coupons ADD CONSTRAINT coupon_uppercase CHECK (code = UPPER(code));
ALTER TABLE customer_addresses ADD CONSTRAINT postal_code_format CHECK (postal_code ~ '^[0-9]{6}$');
CREATE UNIQUE INDEX one_primary_address ON customer_addresses(customer_id) WHERE is_primary;
CREATE INDEX orders_customer_day ON orders(customer_id, ordered_on);
