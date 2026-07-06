SELECT * FROM customer;
SELECT * FROM category;
SELECT * FROM product;
SELECT * FROM orders;
SELECT * FROM order_item;

-- 1. Lấy các đơn hàng status = 'COMPLETED'
with 
    order_detail as (
    SELECT 
        orders.customer_id,
        orders.id as order_id,
        orders.status,
        json_agg(
            json_build_object(
                'id', order_item.id,
                'product', product.name,
                'category', category.name,
                'quantity', order_item.quantity
            )
        ) as order_item,
        SUM(order_item.quantity * order_item.price) AS amount
    FROM orders
        JOIN order_item ON orders.id = order_item.order_id
        JOIN product ON order_item.product_id = product.id
        JOIN category ON product.category_id = category.id
    WHERE orders.status = 'COMPLETED'
    GROUP BY orders.id, orders.status     
    )
SELECT  customer.name, 
json_agg(
    json_build_object(
        'order_id', order_detail.order_id,
        'status', order_detail.status,
        'order_item', order_detail.order_item,
        'amount', order_detail.amount
    )
)
FROM customer
JOIN order_detail ON order_detail.customer_id = customer.id
GROUP BY customer.id, customer.name;

-- 2. Tính doanh thu của từng khách hàng
-- |customer_id|customer_name|city|order_count|revenue|
with order_revenue as (
    SELECT
        orders.customer_id,
        orders.id as order_id,
        SUM(order_item.quantity * order_item.price) as calc_amount
    FROM orders
    JOIN order_item ON orders.id = order_item.order_id
    GROUP BY orders.id, orders.customer_id
) 
SELECT
    customer.id,
    customer.name,
    customer.city,
    COUNT(order_revenue.order_id) as order_count,
    COALESCE(SUM(order_revenue.calc_amount), 0) as revenue
FROM customer
LEFT JOIN order_revenue ON customer.id = order_revenue.customer_id
GROUP BY customer.id, customer.name, customer.city;

-- 3. Trong mỗi thành phố tìm top 3 khách hàng có doanh thu cao nhất,
-- nếu bằng doanh thu thì ưu tiên người có nhiều đơn hơn.
with 
    customer_revenue as(
        SELECT
            customer.id, customer.name, customer.city,
            COUNT(DISTINCT orders.id) as order_count,
            SUM(order_item.quantity * order_item.price) as total_revenue
        FROM 
            customer
        JOIN orders ON customer.id = orders.customer_id
        JOIN order_item ON orders.id = order_item.order_id
        GROUP BY customer.id, customer.name, customer.city
    ),
    ranked_customers as(
        SELECT
            city, name, total_revenue, order_count,
            RANK() OVER(
                PARTITION BY city
                ORDER BY total_revenue DESC, order_count DESC  
            ) as ranking
        FROM customer_revenue
    )
SELECT  
    city,
    json_agg(
        json_build_object(
            'customer',name,
            'revenue',total_revenue,
            'order_count',order_count,
            'rank', ranking
        )
    ) as top_3_customers
FROM ranked_customers
WHERE ranking <= 3
GROUP BY city;

--4. Với mỗi khách hàng Top 3 tìm sản phẩm mua nhiều nhất, 
--nếu bằng số lượng chọn sản phẩm có doanh thu lớn hơn.
WITH
    customer_revenue AS (
        SELECT
            c.id, c.name, c.city,
            COUNT(DISTINCT o.id) AS order_count,
            SUM(oi.quantity * oi.price) AS total_revenue
        FROM customer c
        JOIN orders o ON c.id = o.customer_id
        JOIN order_item oi ON o.id = oi.order_id
        GROUP BY c.id, c.name, c.city
    ),
    ranked_customers AS (
        SELECT
            id, name, city, order_count, total_revenue,
            RANK() OVER (
                PARTITION BY city
                ORDER BY total_revenue DESC,
                         order_count DESC
            ) AS ranking
        FROM customer_revenue
    ),
    top3_customers AS (
        SELECT *
        FROM ranked_customers
        WHERE ranking <= 3
    ),
    customer_product AS (
        SELECT
            tc.city,
            tc.id AS customer_id,
            tc.name AS customer_name,
            p.id AS product_id,
            p.name AS product_name,
            SUM(oi.quantity) AS qty,
            SUM(oi.quantity * oi.price) AS product_revenue
        FROM top3_customers tc
        JOIN orders o ON tc.id = o.customer_id
        JOIN order_item oi ON o.id = oi.order_id
        JOIN product p ON oi.product_id = p.id
        GROUP BY tc.city, tc.id, tc.name, p.id, p.name
    ),
    ranked_product AS (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY customer_id
                ORDER BY
                    qty DESC,
                    product_revenue DESC
            ) AS rn
        FROM customer_product
    )

SELECT
    city, customer_name, product_name, qty, product_revenue
FROM ranked_product
WHERE rn = 1
ORDER BY
    city,
    customer_name;

--5 Sắp xếp City ASC Revenue DESC
--|City|Customer|Revenue|Orders|Favorite Product|Bought Quantity|
WITH
    customer_revenue AS (
        SELECT
            c.id, c.name, c.city,
            COUNT(DISTINCT o.id) AS order_count,
            SUM(oi.quantity * oi.price) AS total_revenue
        FROM customer c
        JOIN orders o ON c.id = o.customer_id
        JOIN order_item oi ON o.id = oi.order_id
        GROUP BY c.id, c.name, c.city
    ),
    customer_product AS (
        SELECT
            c.id AS customer_id,
            p.name AS product_name,
            SUM(oi.quantity) AS qty,
            SUM(oi.quantity * oi.price) AS product_revenue
        FROM customer c
        JOIN orders o ON c.id = o.customer_id
        JOIN order_item oi ON o.id = oi.order_id
        JOIN product p ON oi.product_id = p.id
        GROUP BY c.id, p.name
    ),
    ranked_product AS (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY customer_id
                ORDER BY
                    qty DESC,
                    product_revenue DESC
            ) AS rn
        FROM customer_product
    )

SELECT
    cr.city AS "City",
    cr.name AS "Customer",
    cr.total_revenue AS "Revenue",
    cr.order_count AS "Orders",
    rp.product_name AS "Favorite Product",
    rp.qty AS "Bought Quantity"

FROM customer_revenue cr
JOIN ranked_product rp ON cr.id = rp.customer_id
WHERE rp.rn = 1
ORDER BY cr.city ASC, cr.total_revenue DESC;