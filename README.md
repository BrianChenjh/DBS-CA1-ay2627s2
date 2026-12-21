# HydroMax Shop - DBS CA1

ST0525 Database Systems
AY2026/2027 Semester 2

## Project Features

- Create, retrieve, update and delete reviews.
- Create, retrieve and delete comments.
- Support nested comment replies.
- Admin sales dashboard with filtering, sorting and aggregation.
- Export sales summary results as CSV.

## Prerequisites

- Node.js and npm
- PostgreSQL
- pgAdmin

## Database Setup

Create a PostgreSQL database named ecommerce.

Restore the database using the database backup provided in the final submission. The backup contains the required tables, data and SQL functions.

## Application Setup

Open the terminal in the project folder and run:

```bash
cd ecommerce
npm install
```

Create or configure the .env file inside the ecommerce folder:

```env
PORT=3000
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_postgresql_password
DB_NAME=ecommerce
JWT_SECRET=your_own_random_secret
JWT_EXPIRES_IN=1h
```

Replace the placeholder password and JWT secret with your own values.

## Run the Application

```bash
npm run dev
```

Open the following URL in your browser:

http://localhost:3000

Use the demo customer or administrator credentials displayed on the login page.

## Testing Evidence

SQL implementation files are located in ecommerce/SQL.

Testing screenshots are located in ecommerce/Screenshots.