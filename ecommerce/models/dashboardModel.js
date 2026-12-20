const { query } = require("../config/database");

const getSaleOrderSummary = async (gender, productType, sortBy) => {
    const result = await query(
        "SELECT * FROM get_sale_order_summary($1, $2, $3)",
        [gender, productType, sortBy]
    );

    return result.rows;
};

module.exports = { getSaleOrderSummary };