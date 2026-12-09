CREATE OR REPLACE FUNCTION get_sale_order_summary(p_gender CHAR,p_product_type VARCHAR,p_sort_by VARCHAR)

RETURNS TABLE (product_type VARCHAR,total_quantity NUMERIC,total_sales NUMERIC)

AS $$
BEGIN
    RETURN QUERY
    SELECT p.product_type,
           SUM(soi.quantity),
           SUM(soi.quantity * p.unit_price)
    FROM member m
    JOIN sale_order so ON m.id = so.member_id
    JOIN sale_order_item soi ON so.id = soi.sale_order_id
    JOIN product p ON soi.product_id = p.id
    WHERE so.status = 'COMPLETED'
    AND (p_gender IS NULL OR m.gender = p_gender)
    AND (p_product_type IS NULL OR p.product_type = p_product_type)
    GROUP BY p.product_type
    ORDER BY
        CASE WHEN p_sort_by = 'quantity'
             THEN SUM(soi.quantity)
             ELSE SUM(soi.quantity * p.unit_price)
        END DESC,
        p.product_type;
END;
$$
LANGUAGE plpgsql;