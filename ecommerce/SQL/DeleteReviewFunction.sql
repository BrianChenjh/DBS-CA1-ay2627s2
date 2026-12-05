CREATE OR REPLACE FUNCTION delete_review(
    p_review_id INTEGER,
    p_member_id INTEGER
)
RETURNS VOID
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM review
        WHERE id = p_review_id
        AND member_id = p_member_id
    ) THEN
        RAISE EXCEPTION 'You can only delete your own reviews';
    END IF;

    DELETE FROM comment
    WHERE review_id = p_review_id;

    DELETE FROM review
    WHERE id = p_review_id
    AND member_id = p_member_id;
END;
$$
LANGUAGE plpgsql;