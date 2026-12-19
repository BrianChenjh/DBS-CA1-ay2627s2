const commentModel = require("../models/commentModel");

const createComment = async (req, res) => {
  try {
    const { review_id, parent_comment_id, comment_text } = req.body;

    const comment = await commentModel.createComment(
      review_id, req.user.id, parent_comment_id, comment_text
    );

    res.status(201).json({
      success: true,
      message: "Comment created successfully.",
      comment
    });
  } catch (err) {
    console.error(err);

    if (err.code === "P0001") {
      return res.status(400).json({
        success: false,
        message: err.message
      });
    }

    res.status(500).json({ success: false, message: "Server error." });
  }
};

const getComments = async (req, res) => {
  try {
    const { id } = req.params;
    const comments = await commentModel.getComments(id);

    res.json({ success: true, comments });
  } catch (err) {
    console.error(err);

    if (err.code === "P0001") {
      return res.status(400).json({
        success: false,
        message: err.message
      });
    }

    res.status(500).json({ success: false, message: "Server error." });
  }
};

const deleteComment = async (req, res) => {
  try {
    const { id } = req.params;

    await commentModel.deleteComment(id, req.user.id);

    res.json({
      success: true,
      message: "Comment deleted successfully."
    });
  } catch (err) {
    console.error(err);

    if (err.code === "P0001") {
      return res.status(400).json({
        success: false,
        message: err.message
      });
    }

    res.status(500).json({ success: false, message: "Server error." });
  }
};

module.exports = { createComment, getComments, deleteComment };