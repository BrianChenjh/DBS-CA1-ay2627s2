const express = require("express");
const router = express.Router();
const dashboardController = require("../controllers/dashboardController");
const { verifyToken, verifyAdmin } = require("../middleware/auth");

router.get(
    "/salesOrderSummary",
    verifyToken,
    verifyAdmin,
    dashboardController.getSaleOrderSummary
);

module.exports = router;