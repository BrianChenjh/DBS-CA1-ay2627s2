CREATE OR REPLACE FUNCTION create_comment(
    p_review_id INTEGER,
    p_member_id INTEGER,
    p_parent_comment_id INTEGER,
    p_comment_text TEXT
)
RETURNS INTEGER
AS $$
DECLARE
    new_comment_id INTEGER;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM review
        WHERE id = p_review_id
    ) THEN
        RAISE EXCEPTION 'Review does not exist';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist';
    END IF;

    IF p_comment_text IS NULL OR TRIM(p_comment_text) = '' THEN
        RAISE EXCEPTION 'Comment cannot be empty';
    END IF;

    IF p_parent_comment_id IS NULL THEN
        IF EXISTS (
            SELECT 1 FROM review
            WHERE id = p_review_id
            AND member_id = p_member_id
        ) THEN
            RAISE EXCEPTION 'You cannot comment directly on your own review';
        END IF;
    ELSE
        IF NOT EXISTS (
            SELECT 1 FROM comment
            WHERE id = p_parent_comment_id
            AND review_id = p_review_id
        ) THEN
            RAISE EXCEPTION 'Invalid parent comment';
        END IF;

        IF EXISTS (
            SELECT 1 FROM review r
            JOIN comment c ON r.id = c.review_id
            WHERE r.id = p_review_id
            AND r.member_id = p_member_id
            AND c.id = p_parent_comment_id
            AND c.member_id = p_member_id
        ) THEN
            RAISE EXCEPTION 'You can only reply to other members on your own review';
        END IF;
    END IF;

    INSERT INTO comment (
        review_id,
        member_id,
        parent_comment_id,
        comment_text
    )
    VALUES (
        p_review_id,
        p_member_id,
        p_parent_comment_id,
        p_comment_text
    )
    RETURNING id INTO new_comment_id;

    RETURN new_comment_id;
END;
$$
LANGUAGE plpgsql;