// Basic instructions are provided to guide students.
// Students are required to implement any additional code deem necessary
// for their app to work.
document.addEventListener("DOMContentLoaded", () => {
  const token = localStorage.getItem("token");
  const role = localStorage.getItem("role");

  // Redirect non-admins away
  if (!token || parseInt(role) !== 1) {
    window.location.href = "/auth/login";
    return;
  }

  const username = localStorage.getItem("username") || "Admin";
  document.getElementById("navUsername").textContent = username;

  // Set default date range: last 6 months to today
  const today = new Date();
  const sixMonthsAgo = new Date();
  sixMonthsAgo.setMonth(today.getMonth() - 6);

  document.getElementById("endDate").value = formatDate(today);
  document.getElementById("startDate").value = formatDate(sixMonthsAgo);
});

function formatDate(date) {
  return date.toISOString().split("T")[0];
}

// =============================================================
// TODO: Implement this function to load the sales order summary
// This function should:
// 1. Read the filter values from the form
// 2. Send a GET request to the API endpoint with the filters
// 3. Display the results in the table 
// 4. Update the stat cards with the summary data
// =============================================================
async function loadSummary() {
  // TODO: Students to implement this function

  const token = localStorage.getItem("token");
  const gender = document.getElementById("genderFilter").value;
  const productType = document.getElementById("productCategory").value;
  const sortBy = document.getElementById("sortBy").value;
  const message = document.getElementById("message");

  message.className = "message hidden";

  const params = new URLSearchParams({
    gender: gender,
    product_type: productType,
    sort_by: sortBy
  });

  try {
    const response = await fetch(
      "/api/admin/dashboard/salesOrderSummary?" + params.toString(),
      {
        headers: {
          Authorization: "Bearer " + token
        }
      }
    );

    const data = await response.json();

    if (data.success) {
      renderTable(data.summary);
      updateStatCards(data.summary);
    } else {
      clearTable();
      showMessage(message, data.message, "error");
    }

  } catch (err) {
    console.error(err);
    clearTable();
    showMessage(message, "Unable to retrieve sales summary.", "error");
  }
}

// =============================================================
// TODO: Implement this function to render the table
// This function should:
// 1. Accept an array of rows as a parameter
// 2. Loop through the rows and generate HTML table rows
// 3. Dispaly the rows in the table body
// =============================================================
function renderTable(rows) {
  // TODO: Students to implement this function

  const tbody = document.getElementById("summaryTableBody");
  const countEl = document.getElementById("resultCount");

  tbody.innerHTML = "";
  countEl.textContent = rows.length + " results found";

  if (rows.length === 0) {
    tbody.innerHTML = `
      <tr>
        <td colspan="3" class="table-placeholder">
          No sales records found.
        </td>
      </tr>`;
    return;
  }

  for (let i = 0; i < rows.length; i++) {
    const row = rows[i];

    const tr = document.createElement("tr");

    const productType = document.createElement("td");
    productType.textContent = row.productType;

    const totalQuantity = document.createElement("td");
    totalQuantity.textContent = row.totalQuantity;

    const totalSales = document.createElement("td");
    totalSales.textContent = "S$" + Number(row.totalSales).toFixed(2);

    tr.appendChild(productType);
    tr.appendChild(totalQuantity);
    tr.appendChild(totalSales);

    tbody.appendChild(tr);
  }
}

// =============================================================
// TODO: Implement this function to update the stat cards
// This function should:
// 1. Accept an array of rows as a parameter
// 2. Calculate the total orders, total revenue, total customers
//    and average order value 
// 3. Display the values in the stat cards
// =============================================================
function updateStatCards(rows) {
  // TODO: Students to implement this function

  // Calculate statistics based on the aggregated SQL results
  let totalQuantity = 0;
  let totalRevenue = 0;

  for (let i = 0; i < rows.length; i++) {
    totalQuantity += Number(rows[i].totalQuantity);
    totalRevenue += Number(rows[i].totalSales);
  }

  const totalCategories = rows.length;
  let averageRevenue = 0;

  if (totalQuantity > 0) {
    averageRevenue = totalRevenue / totalQuantity;
  }

  document.getElementById("statTotalOrders").textContent =
    totalQuantity;

  document.getElementById("statTotalRevenue").textContent =
    "S$" + totalRevenue.toFixed(2);

  document.getElementById("statTotalCustomers").textContent =
    totalCategories;

  document.getElementById("statAvgOrder").textContent =
    "S$" + averageRevenue.toFixed(2);
}

function clearTable() {
  const tbody = document.getElementById("summaryTableBody");
  const countEl = document.getElementById("resultCount");
  countEl.textContent = "No data loaded";
  tbody.innerHTML = `
    <tr>
      <td colspan="3" class="table-placeholder">
        <div class="placeholder-content">
          <div class="placeholder-icon">📊</div>
          <p>Use the filters above and click <strong>Search</strong> to load data.</p>
        </div>
      </td>
    </tr>`;

  // Reset stat cards
  ["statTotalOrders", "statTotalRevenue", "statTotalCustomers", "statAvgOrder"]
    .forEach((id) => {
      document.getElementById(id).textContent = "–";
    });
}

function resetFilters() {
  const today = new Date();
  const sixMonthsAgo = new Date();
  sixMonthsAgo.setMonth(today.getMonth() - 6);

  document.getElementById("startDate").value = formatDate(sixMonthsAgo);
  document.getElementById("endDate").value = formatDate(today);
  document.getElementById("productCategory").value = "";
  document.getElementById("sortBy").value = "sales";
  document.getElementById("genderFilter").value = "";
  document.getElementById("statusFilter").value = "COMPLETED";

  clearTable();
  document.getElementById("message").className = "message hidden";
}

// =============================================================
// TODO: Implement this function to export the table as CSV
// This function should:
// 1. Read the table rows from the HTML table
// 2. Convert the rows to CSV format
// 3. Trigger a file download
// =============================================================
function exportCSV() {
  // Optional: Students to implement this function

  const tbody = document.getElementById("summaryTableBody");
  const rows = tbody.querySelectorAll("tr");
  const message = document.getElementById("message");

  if (rows.length === 0 || rows[0].cells.length !== 3) {
    showMessage(message, "No data available to export.", "error");
    return;
  }

  let csv = "Product Type,Total Quantity,Total Sales\n";

  for (let i = 0; i < rows.length; i++) {
    const cells = rows[i].querySelectorAll("td");
    const values = [];

    for (let j = 0; j < cells.length; j++) {
      const value = cells[j].textContent.replace(/"/g, '""');
      values.push('"' + value + '"');
    }

    csv += values.join(",") + "\n";
  }

  const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);

  const link = document.createElement("a");
  link.href = url;
  link.download = "sales_order_summary.csv";

  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);

  URL.revokeObjectURL(url);
}

function showMessage(el, msg, type) {
  el.textContent = msg;
  el.className = `message ${type}`;
}

function logout() {
  localStorage.clear();
  window.location.href = "/auth/login";
}