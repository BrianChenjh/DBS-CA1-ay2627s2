// TODO: Implement the code for the review update functionality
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

    const reviewForm = document.getElementById("reviewForm");
    const message = document.getElementById("message");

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

            document.getElementById("rating").value =
                selectedReview.rating;

            document.getElementById("reviewText").value =
                selectedReview.reviewText;

            reviewForm.hidden = false;
        } else {
            message.textContent = data.message;
            return;
        }
    } catch (err) {
        message.textContent = "Unable to retrieve review.";
        return;
    }

    // Update review
    reviewForm.addEventListener("submit", async (event) => {
        event.preventDefault();

        const rating = document.getElementById("rating").value;
        const reviewText = document.getElementById("reviewText").value;

        try {
            const response = await fetch("/api/review/update/" + reviewId, {
                method: "PUT",
                headers: {
                    "Content-Type": "application/json",
                    "Authorization": "Bearer " + token
                },
                body: JSON.stringify({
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
            message.textContent = "Unable to update review.";
            message.style.color = "red";
        }
    });
});