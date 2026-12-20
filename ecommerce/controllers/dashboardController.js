const dashboardModel = require("../models/dashboardModel");

const getSaleOrderSummary = async (req, res) => {
    try {
        const { gender, product_type, sort_by } = req.query;

        const summary = await dashboardModel.getSaleOrderSummary(
            gender || null,
            product_type || null,
            sort_by || "sales"
        );

        res.json({
            success: true,
            summary
        });

    } catch (err) {
        console.error(err);

        res.status(500).json({
            success: false,
            message: "Server error."
        });
    }
};

module.exports = { getSaleOrderSummary };