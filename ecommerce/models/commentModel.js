const { query } = require("../config/database");

const createComment = async (reviewId, memberId, parentCommentId, commentText) => {
  const result = await query(
    "SELECT create_comment($1, $2, $3, $4) AS id",
    [reviewId, memberId, parentCommentId, commentText]
  );
  return result.rows[0];
};

const getComments = async (reviewId) => {
  const result = await query(
    `SELECT comment_id, review_id, member_id, username,
            parent_comment_id, comment_text,
            CAST(created_at AS TEXT) AS created_at
     FROM get_comments($1)`,
    [reviewId]
  );
  return result.rows;
};

const deleteComment = async (commentId, memberId) => {
  await query(
    "SELECT delete_comment($1, $2)",
    [commentId, memberId]
  );
};

module.exports = { createComment, getComments, deleteComment };