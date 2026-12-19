let allProducts = [];

document.addEventListener("DOMContentLoaded", () => {
  const username = localStorage.getItem("username") || "User";
  document.getElementById("navUsername").textContent = username;

  const token = localStorage.getItem("token");
  if (!token) {
    window.location.href = "/auth/login";
    return;
  }
  loadProducts();
});

// =============================================================
// TODO: Implement this function to create a comment
// This function should:
// 1. Read the review ID and comment text from the form
// 2. Send a POST request to /api/comment/create
// 3. Display a success or error message
// =============================================================
async function createComment(reviewId, parentCommentId, commentText) {
  const token = localStorage.getItem("token");

  const res = await fetch("/api/comment/create", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: "Bearer " + token
    },
    body: JSON.stringify({
      review_id: reviewId,
      parent_comment_id: parentCommentId,
      comment_text: commentText
    })
  });

  return await res.json();
}

// =============================================================
// TODO: Implement this function to delete a comment
// This function should:
// 1. Read the comment ID from the form
// 2. Send a DELETE request to /api/comment/delete
// 3. Display a success or error message
// =============================================================
async function deleteComment(commentId) {
  const token = localStorage.getItem("token");

  const res = await fetch("/api/comment/delete/" + commentId, {
    method: "DELETE",
    headers: {
      Authorization: "Bearer " + token
    }
  });

  return await res.json();
}

async function loadProducts() {
  const token = localStorage.getItem("token");
  try {
    const res = await fetch("/api/product/retrieve/all", {
      headers: { Authorization: `Bearer ${token}` },
    });
    const data = await res.json();
    if (data.success) {
      allProducts = data.products;
      renderProducts(allProducts);
    } else {
      showError(data.message);
    }
  } catch (err) {
    showError("Failed to load products. Please try again.");
  }
}

function renderProducts(products) {
  const grid = document.getElementById("productGrid");
  const countEl = document.getElementById("productCount");

  countEl.textContent = `Showing ${products.length} product${products.length !== 1 ? "s" : ""}`;

  if (products.length === 0) {
    grid.innerHTML = `
      <div class="no-results">
        <div class="no-results-icon">🔍</div>
        <h3>No products found</h3>
        <p>Try adjusting your search or filter.</p>
      </div>`;
    return;
  }

  grid.innerHTML = products.map((p) => {
    const stockClass = p.stockQuantity === 0 ? "out" : p.stockQuantity < 20 ? "low" : "";
    const stockLabel = p.stockQuantity === 0 ? "Out of Stock" : `${p.stockQuantity} in stock`;
    return `
      <div class="product-card">
        <div class="product-image-wrapper">
          <div class="product-image-placeholder">🍶</div>
          <span class="product-type-badge">${p.productType || "Bottle"}</span>
        </div>
        <div class="product-body">
          <div class="product-name">${p.name}</div>
          <div class="product-description">${p.description || "No description available."}</div>
          <div class="product-country">🌏 Made in ${p.country || "N/A"}</div>
          <div class="product-meta">
            <span class="product-price">S$${parseFloat(p.unitPrice).toFixed(2)}</span>
            <span class="product-stock ${stockClass}">${stockLabel}</span>
          </div>
          <button class="btn-review" onclick="goToReview(${p.id}, '${encodeURIComponent(p.name)}')">
            ✍️ Write a Review
          </button>

          <button class="btn-review" onclick="loadProductReviews(${p.id})">
            View Reviews
          </button>

          <div id="reviews-${p.id}"></div>
        </div>
      </div>`;
  }).join("");
}

function filterProducts() {
  const search = document.getElementById("searchInput").value.toLowerCase();
  const category = document.getElementById("categoryFilter").value;
  const sort = document.getElementById("sortFilter").value;

  let filtered = allProducts.filter((p) => {
    const matchSearch =
      p.name.toLowerCase().includes(search) ||
      (p.description && p.description.toLowerCase().includes(search));
    const matchCategory = !category || p.productType === category;
    return matchSearch && matchCategory;
  });

  if (sort === "price-asc") filtered.sort((a, b) => a.unitPrice - b.unitPrice);
  else if (sort === "price-desc") filtered.sort((a, b) => b.unitPrice - a.unitPrice);
  else if (sort === "name-asc") filtered.sort((a, b) => a.name.localeCompare(b.name));

  renderProducts(filtered);
}

function goToReview(productId, productName) {
  localStorage.setItem("selectedProductId", productId);
  localStorage.setItem("selectedProductName", decodeURIComponent(productName));
  window.location.href = "/review/create";
}

function logout() {
  localStorage.clear();
  window.location.href = "/auth/login";
}

function showError(msg) {
  const el = document.getElementById("message");
  el.textContent = msg;
  el.className = "message error";
}

async function loadProductReviews(productId) {
  const token = localStorage.getItem("token");
  const reviewList = document.getElementById("reviews-" + productId);

  try {
    const res = await fetch("/api/product/retrieve/" + productId, {
      headers: {
        Authorization: "Bearer " + token
      }
    });

    const data = await res.json();

    reviewList.innerHTML = "";

    if (data.success) {
      const heading = document.createElement("h3");
      heading.textContent = "Product Reviews";
      reviewList.appendChild(heading);

      if (data.reviews.length === 0) {
        const message = document.createElement("p");
        message.textContent = "No reviews found.";
        reviewList.appendChild(message);
        return;
      }

      for (let i = 0; i < data.reviews.length; i++) {
        const review = data.reviews[i];

        const reviewBox = document.createElement("div");

        const username = document.createElement("strong");
        username.textContent = review.memberUsername;

        const rating = document.createElement("p");
        rating.textContent = "Rating: " + review.rating + "/5";

        const reviewText = document.createElement("p");
        reviewText.textContent = review.reviewText;

        reviewBox.appendChild(username);
        reviewBox.appendChild(rating);
        reviewBox.appendChild(reviewText);

        reviewList.appendChild(reviewBox);

        displayComments(review.id, reviewBox);
      }
    } else {
      reviewList.textContent = data.message;
    }
  } catch (err) {
    reviewList.textContent = "Unable to retrieve product reviews.";
  }
}

async function displayComments(reviewId, reviewBox) {
  const token = localStorage.getItem("token");
  const currentUser = localStorage.getItem("username");

  let parentCommentId = null;

  const heading = document.createElement("h4");
  heading.textContent = "Comments";

  const commentList = document.createElement("div");

  const replyLabel = document.createElement("p");
  replyLabel.textContent = "Write a comment";

  const commentInput = document.createElement("textarea");
  commentInput.placeholder = "Enter your comment";
  commentInput.style.width = "100%";

  const postButton = document.createElement("button");
  postButton.textContent = "Post Comment";

  const cancelButton = document.createElement("button");
  cancelButton.textContent = "Cancel Reply";
  cancelButton.hidden = true;

  const message = document.createElement("p");

  reviewBox.appendChild(heading);
  reviewBox.appendChild(commentList);
  reviewBox.appendChild(replyLabel);
  reviewBox.appendChild(commentInput);
  reviewBox.appendChild(postButton);
  reviewBox.appendChild(cancelButton);
  reviewBox.appendChild(message);

  function resetReply() {
    parentCommentId = null;
    replyLabel.textContent = "Write a comment";
    cancelButton.hidden = true;
  }

  cancelButton.addEventListener("click", resetReply);

  // Retrieve comments
  async function refreshComments() {
    try {
      const res = await fetch("/api/comment/retrieve/" + reviewId, {
        headers: {
          Authorization: "Bearer " + token
        }
      });

      const data = await res.json();

      commentList.innerHTML = "";

      if (data.success) {
        if (data.comments.length === 0) {
          commentList.textContent = "No comments found.";
          return;
        }

        renderCommentTree(
          data.comments,
          null,
          commentList,
          currentUser,
          selectReply,
          removeComment
        );
      } else {
        commentList.textContent = data.message;
      }
    } catch (err) {
      commentList.textContent = "Unable to retrieve comments.";
    }
  }

  // Select a comment to reply to
  function selectReply(comment) {
    parentCommentId = comment.commentId;
    replyLabel.textContent = "Replying to " + comment.username;
    cancelButton.hidden = false;
    commentInput.focus();
  }

  // Submit comment or reply
  postButton.addEventListener("click", async () => {
    try {
      const data = await createComment(
        reviewId,
        parentCommentId,
        commentInput.value
      );

      message.textContent = data.message;

      if (data.success) {
        message.style.color = "green";
        commentInput.value = "";
        resetReply();
        await refreshComments();
      } else {
        message.style.color = "red";
      }
    } catch (err) {
      message.textContent = "Unable to create comment.";
      message.style.color = "red";
    }
  });

  // Delete selected comment
  async function removeComment(commentId) {
    if (!confirm("Are you sure you want to delete this comment?")) {
      return;
    }

    try {
      const data = await deleteComment(commentId);

      message.textContent = data.message;

      if (data.success) {
        message.style.color = "green";
        resetReply();
        await refreshComments();
      } else {
        message.style.color = "red";
      }
    } catch (err) {
      message.textContent = "Unable to delete comment.";
      message.style.color = "red";
    }
  }

  await refreshComments();
}

// Display nested comments
function renderCommentTree(comments, parentId, container,
                           currentUser, selectReply, removeComment) {

  for (let i = 0; i < comments.length; i++) {
    const comment = comments[i];

    if (comment.parentCommentId === parentId) {
      const commentBox = document.createElement("div");
      commentBox.style.marginTop = "10px";
      commentBox.style.marginLeft = "12px";
      commentBox.style.borderLeft = "2px solid #cccccc";
      commentBox.style.paddingLeft = "10px";

      const username = document.createElement("strong");
      username.textContent = comment.username;

      const text = document.createElement("p");
      text.textContent = comment.commentText;

      const replyButton = document.createElement("button");
      replyButton.textContent = "Reply";

      replyButton.addEventListener("click", () => {
        selectReply(comment);
      });

      commentBox.appendChild(username);
      commentBox.appendChild(text);
      commentBox.appendChild(replyButton);

      if (comment.username === currentUser) {
        const deleteButton = document.createElement("button");
        deleteButton.textContent = "Delete";

        deleteButton.addEventListener("click", () => {
          removeComment(comment.commentId);
        });

        commentBox.appendChild(deleteButton);
      }

      container.appendChild(commentBox);

      renderCommentTree(
        comments,
        comment.commentId,
        commentBox,
        currentUser,
        selectReply,
        removeComment
      );
    }
  }
}