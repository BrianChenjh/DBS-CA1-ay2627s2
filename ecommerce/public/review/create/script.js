document.addEventListener("DOMContentLoaded", async () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    const productSelect = document.getElementById("productId");
    const reviewForm = document.getElementById("reviewForm");
    const message = document.getElementById("message");

    // Retrieve all products
    try {
        const response = await fetch("/api/product/retrieve/all", {
            headers: {
                "Authorization": "Bearer " + token
            }
        });

        const data = await response.json();

        if (data.success) {
            for (let i = 0; i < data.products.length; i++) {
                const product = data.products[i];

                const option = document.createElement("option");
                option.value = product.id;
                option.textContent = product.name;

                productSelect.appendChild(option);
            }
        } else {
            message.textContent = data.message;
        }
    } catch (err) {
        message.textContent = "Unable to retrieve products.";
    }

    // Create review
    reviewForm.addEventListener("submit", async (event) => {
        event.preventDefault();

        const productId = document.getElementById("productId").value;
        const rating = document.getElementById("rating").value;
        const reviewText = document.getElementById("reviewText").value;

        try {
            const response = await fetch("/api/review/create", {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                    "Authorization": "Bearer " + token
                },
                body: JSON.stringify({
                    product_id: productId,
                    rating: rating,
                    review_text: reviewText
                })
            });

            const data = await response.json();

            message.textContent = data.message;

            if (data.success) {
                message.style.color = "green";
            } else {
                message.style.color = "red";
            }
        } catch (err) {
            message.textContent = "Unable to create review.";
            message.style.color = "red";
        }
    });
});