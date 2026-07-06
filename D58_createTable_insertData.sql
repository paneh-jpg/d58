
CREATE TABLE customer (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT NOT NULL,

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,
    updated_at TIMESTAMPTZ,
    updated_by BIGINT,
    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO customer
(
    name,
    city,
    created_by,
    updated_at,
    updated_by,
    deleted_at,
    deleted_by,
    is_active
)
SELECT
    'Customer ' || gs,
    (
        ARRAY[
            'Ha Noi',
            'Hai Phong',
            'Da Nang',
            'Hue',
            'Can Tho',
            'Ho Chi Minh',
            'Nghe An',
            'Nam Dinh',
            'Quang Ninh',
            'Thai Binh'
        ]
    )[floor(random()*10+1)],
    1,
    now(),
    1,
    CASE WHEN random() < 0.02 THEN now() END,
    CASE WHEN random() < 0.02 THEN 1 END,
    random() > 0.02
FROM generate_series(1,2000) gs;


CREATE TABLE category (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,
    updated_at TIMESTAMPTZ,
    updated_by BIGINT,
    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO category(name, created_by)
SELECT
    'Category ' || gs,
    1
FROM generate_series(1,20) gs;

CREATE TABLE product (
    id BIGSERIAL PRIMARY KEY,
    category_id BIGINT NOT NULL REFERENCES category(id),
    name TEXT NOT NULL,
    price NUMERIC(12,2) NOT NULL,

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,
    updated_at TIMESTAMPTZ,
    updated_by BIGINT,
    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO product
(
    category_id,
    name,
    price,
    created_by,
    updated_at,
    updated_by,
    deleted_at,
    deleted_by,
    is_active
)
SELECT
    floor(random()*20+1),
    'Product ' || gs,
    round((100000 + random()*9000000)::numeric,2),
    1,
    now(),
    1,
    NULL,
    NULL,
    TRUE
FROM generate_series(1,500) gs;

CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES customer(id),
    order_date DATE NOT NULL,
    status TEXT NOT NULL,
    total_amount NUMERIC(14,2),

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,
    updated_at TIMESTAMPTZ,
    updated_by BIGINT,
    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO orders
(
    customer_id,
    order_date,
    status,
    total_amount,
    created_by,
    updated_at,
    updated_by,
    deleted_at,
    deleted_by,
    is_active
)
SELECT
    floor(random()*2000+1),
    CURRENT_DATE - floor(random()*365)::int,
    (
        ARRAY[
            'PENDING',
            'PROCESSING',
            'COMPLETED',
            'CANCELLED'
        ]
    )[floor(random()*4+1)],
    round((100000 + random()*9000000)::numeric,2),
    1,
    now(),
    1,
    NULL,
    NULL,
    TRUE
FROM generate_series(1,2000);

CREATE TABLE order_item (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id),
    product_id BIGINT NOT NULL REFERENCES product(id),
    quantity INT NOT NULL,
    price NUMERIC(12,2),

    created_at TIMESTAMPTZ DEFAULT now(),
    created_by BIGINT,
    updated_at TIMESTAMPTZ,
    updated_by BIGINT,
    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO order_item
(
    order_id,
    product_id,
    quantity,
    price,
    created_by,
    updated_at,
    updated_by,
    deleted_at,
    deleted_by,
    is_active
)
SELECT
    floor(random()*2000+1),
    floor(random()*500+1),
    floor(random()*10+1),
    round((50000 + random()*500000)::numeric,2),
    1,
    now(),
    1,
    NULL,
    NULL,
    TRUE
FROM generate_series(1,5000);

