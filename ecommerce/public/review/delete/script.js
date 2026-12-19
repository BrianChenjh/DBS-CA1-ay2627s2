// TODO: Implement the code to delete a review and its associated comments
document.addEventListener("DOMContentLoaded", async () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    const params = new URLSearchParams(window.location.search);
    const reviewId = params.get("id");

    const message = document.getElementById("message");
    const deleteButton = document.getElementById("deleteButton");

    // Retrieve the selected review
    try {
        const response = await fetch("/api/review/retrieve/all", {
            headers: {
                "Authorization": "Bearer " + token
            }
        });

        const data = await response.json();

        if (data.success) {
            let selectedReview = null;

            for (let i = 0; i < data.reviews.length; i++) {
                if (String(data.reviews[i].reviewId) === reviewId) {
                    selectedReview = data.reviews[i];
                    break;
                }
            }

            if (selectedReview === null) {
                message.textContent = "Review not found.";
                return;
            }

            document.getElementById("productName").textContent =
                selectedReview.productName;

            document.getElementById("rating").textContent =
                selectedReview.rating;

            document.getElementById("reviewText").textContent =
                selectedReview.reviewText;

            document.getElementById("reviewDetails").hidden = false;
        } else {
            message.textContent = data.message;
            return;
        }
    } catch (err) {
        message.textContent = "Unable to retrieve review.";
        return;
    }

    // Delete review
    deleteButton.addEventListener("click", async () => {
        try {
            const response = await fetch("/api/review/delete/" + reviewId, {
                method: "DELETE",
                headers: {
                    "Authorization": "Bearer " + token
                }
            });

            const data = await response.json();

            message.textContent = data.message;

            if (data.success) {
                message.style.color = "green";
                deleteButton.disabled = true;
            } else {
                message.style.color = "red";
            }
        } catch (err) {
            message.textContent = "Unable to delete review.";
            message.style.color = "red";
        }
    });
});