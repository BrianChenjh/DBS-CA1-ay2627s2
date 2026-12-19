const reviewModel = require("../models/reviewModel");

const createReview = async (req, res) => {
  try {
    const { product_id, rating, review_text } = req.body;
    const review = await reviewModel.createReview(
      req.user.id, product_id, rating, review_text
    );

    res.status(201).json({
      success: true,
      message: "Review created successfully.",
      review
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

const updateReview = async (req, res) => {
  try {
    const { id } = req.params;
    const { rating, review_text } = req.body;

    await reviewModel.updateReview(
      id, req.user.id, rating, review_text
    );

    res.json({
      success: true,
      message: "Review updated successfully."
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

const deleteReview = async (req, res) => {
  try {
    const { id } = req.params;

    await reviewModel.deleteReview(id, req.user.id);

    res.json({
      success: true,
      message: "Review deleted successfully."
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

const getReviews = async (req, res) => {
  try {
    const reviews = await reviewModel.getReviews(req.user.id);

    res.json({ success: true, reviews });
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

module.exports = { createReview, updateReview, deleteReview, getReviews };