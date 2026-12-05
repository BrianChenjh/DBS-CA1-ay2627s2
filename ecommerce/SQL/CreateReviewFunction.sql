CREATE OR REPLACE FUNCTION create_review(p_member_id INTEGER,p_product_id INTEGER,p_rating INTEGER,p_review_text TEXT)

RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    new_review_id INTEGER;
BEGIN
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review cannot be empty';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM member m
        JOIN member_role mr ON m.role = mr.id
        JOIN sale_order so ON m.id = so.member_id
        JOIN sale_order_item soi ON so.id = soi.sale_order_id
        WHERE m.id = p_member_id
        AND mr.name = 'USER'
        AND soi.product_id = p_product_id
        AND so.status = 'COMPLETED'
    ) THEN
        RAISE EXCEPTION 'You can only review products from completed orders';
    END IF;

    INSERT INTO review (member_id,product_id,rating,review_text)
    VALUES (p_member_id,p_product_id,p_rating,p_review_text)
    RETURNING id INTO new_review_id;

    RETURN new_review_id;
END;
$$;