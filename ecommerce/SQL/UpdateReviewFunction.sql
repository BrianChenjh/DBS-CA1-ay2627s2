CREATE OR REPLACE FUNCTION update_review(
    p_review_id INTEGER,
    p_member_id INTEGER,
    p_rating INTEGER,
    p_review_text TEXT
)
RETURNS VOID
AS $$
BEGIN
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review cannot be empty';
    END IF;

    UPDATE review
    SET rating = p_rating,
        review_text = p_review_text,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_review_id
    AND member_id = p_member_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'You can only update your own reviews';
    END IF;
END;
$$
LANGUAGE plpgsql;