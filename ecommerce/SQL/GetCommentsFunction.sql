CREATE OR REPLACE FUNCTION get_comments(
    p_review_id INTEGER
)
RETURNS TABLE (comment_id INTEGER,review_id INTEGER,member_id INTEGER,username VARCHAR,parent_comment_id INTEGER,comment_text TEXT,created_at TIMESTAMP)

AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM review
        WHERE id = p_review_id
    ) THEN
        RAISE EXCEPTION 'Review does not exist';
    END IF;

    RETURN QUERY
    SELECT c.id, c.review_id, c.member_id,
           m.username, c.parent_comment_id,
           c.comment_text, c.created_at
    FROM comment c
    JOIN member m ON c.member_id = m.id
    WHERE c.review_id = p_review_id
    ORDER BY c.created_at, c.id;
END;
$$
LANGUAGE plpgsql;