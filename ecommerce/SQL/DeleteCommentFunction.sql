CREATE OR REPLACE FUNCTION delete_comment(p_comment_id INTEGER,p_member_id INTEGER
)
RETURNS VOID
AS $$
DECLARE
    v_parent_comment_id INTEGER;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM comment
        WHERE id = p_comment_id
    ) THEN
        RAISE EXCEPTION 'Comment does not exist';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM comment
        WHERE id = p_comment_id
        AND member_id = p_member_id
    ) THEN
        RAISE EXCEPTION 'You can only delete your own comments';
    END IF;

    SELECT parent_comment_id
    INTO v_parent_comment_id
    FROM comment
    WHERE id = p_comment_id;

    UPDATE comment
    SET parent_comment_id = v_parent_comment_id
    WHERE parent_comment_id = p_comment_id;

    DELETE FROM comment
    WHERE id = p_comment_id
    AND member_id = p_member_id;
END;
$$
LANGUAGE plpgsql;