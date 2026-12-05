CREATE OR REPLACE FUNCTION get_reviews(
    p_member_id INTEGER
)
RETURNS TABLE (
    review_id INTEGER,
    product_id INTEGER,
    product_name VARCHAR,
    rating INTEGER,
    review_text TEXT,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
)
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist';
    END IF;

    RETURN QUERY
    SELECT r.id, r.product_id, p.name,
           r.rating, r.review_text,
           r.created_at, r.updated_at
    FROM review r
    JOIN product p ON r.product_id = p.id
    WHERE r.member_id = p_member_id;
END;
$$
LANGUAGE plpgsql;