// TODO: Implement the necessary code to retrieve and
// display all reviews for a product, along with their comments.
document.addEventListener("DOMContentLoaded", async () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    const reviewList = document.getElementById("reviewList");
    const message = document.getElementById("message");

    // Retrieve all reviews of the logged-in member
    try {
        const response = await fetch("/api/review/retrieve/all", {
            headers: {
                "Authorization": "Bearer " + token
            }
        });

        const data = await response.json();

        if (data.success) {
            if (data.reviews.length === 0) {
                message.textContent = "No reviews found.";
                return;
            }

            for (let i = 0; i < data.reviews.length; i++) {
                const review = data.reviews[i];

                const row = document.createElement("tr");

                const product = document.createElement("td");
                product.textContent = review.productName;

                const rating = document.createElement("td");
                rating.textContent = review.rating;

                const reviewText = document.createElement("td");
                reviewText.textContent = review.reviewText;

                const updatedAt = document.createElement("td");
                updatedAt.textContent = new Date(review.updatedAt).toLocaleString();

                const actions = document.createElement("td");

                const updateLink = document.createElement("a");
                updateLink.href = "/review/update?id=" + review.reviewId;
                updateLink.textContent = "Update";

                const deleteLink = document.createElement("a");
                deleteLink.href = "/review/delete?id=" + review.reviewId;
                deleteLink.textContent = "Delete";

                actions.appendChild(updateLink);
                actions.appendChild(document.createTextNode(" | "));
                actions.appendChild(deleteLink);

                row.appendChild(product);
                row.appendChild(rating);
                row.appendChild(reviewText);
                row.appendChild(updatedAt);
                row.appendChild(actions);

                reviewList.appendChild(row);
            }
        } else {
            message.textContent = data.message;
        }
    } catch (err) {
        message.textContent = "Unable to retrieve reviews.";
    }
});