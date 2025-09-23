# README

# Super Blog

In this project, instead of using a simple string login for authentication, I implemented the **built-in authentication system introduced in Ruby on Rails 8**.

With this setup, a user can create a post **either as a registered user or as a guest**:

* If the user is already authenticated, the post is directly associated with their account.
* If the user is **not authenticated**, the system automatically provisions an account for them behind the scenes:
  * A unique **email address** is generated.
  * A secure **password** is created.
  * The post is then linked to this newly created user.

This way, every post in the system always belongs to a valid user account, while still providing a frictionless experience where someone can contribute content without having to explicitly sign up first.

Later, the guest user can log in using the generated credentials (if shared with them), or continue posting as a guest, and all of their content remains properly tied to their user record.

The **Super Blog** is an API built with **Ruby on Rails 8**, following best practices in architecture, testing, and documentation.The project was designed to serve as an example of:

- Modern **Rails API** (Rails 8, Ruby 3.3.6).
- **PostgreSQL** database.
- Automatic API documentation with **Swagger (Rswag)** at `/api-docs`.
- Containerization with **Docker and Docker Compose**.
- Automatic seeding through the API to generate a large volume of data (posts, users, and ratings).
- JSON API pattern
- Restful API

## Features:

- CRUD for **users** and **posts**.
- **Ratings system** (one rating per user per post).
- Endpoint to group **IPs with multiple users**.
- Interactive API documentation via **Swagger UI**.

## Swagger:

Interactive API documentation is available at:

👉 [http://localhost:8080/api-docs](http://localhost:8080/api-docs)

The endpoints are automatically generated with **Rswag** from tests.

## Running with Docker:

### 1. Clone the repository

```bash
git clone https://github.com/ofamosomario/super_blog.git
cd super_blog
```

### 2. Start the containers

```bash
docker compose up --build -d
```

### 3. Create and migrate the database

```bash
docker compose exec app bundle exec rails db:create db:migrate
```

### 4. (Optional) Run API-based seeds

By default, `db/seeds.rb` **does not run API seeding**.
To enable it, use the `RUN_API_SEEDS=true` flag:

```bash
docker compose exec \
  -e RUN_API_SEEDS=true \
  -e SEED_BASE_URL=http://localhost:3000 \
  app bundle exec rails db:seed
```

> ⚠️ This process creates users, posts, and ratings by making real API calls.
> You can configure the volume of data with environment variables like `SEED_USERS`, `SEED_POSTS`, `SEED_IPS`, etc.

### 5. Access the application

- API: [http://localhost:8080](http://localhost:8080)
- Swagger: [http://localhost:8080/api-docs](http://localhost:8080/api-docs)

## Useful Commands

### View logs

```bash
docker compose logs -f app
```

### Access Rails console

```bash
docker compose exec app bundle exec rails console
```

### Run tests (including Rswag)

```bash
docker compose exec app bundle exec rspec
```

Generate/update Swagger files:

```bash
docker compose exec app bundle exec rake rswag:specs:swaggerize
```

## Tech Stack

- **Ruby 3.3.6**
- **Rails 8.0.2**
- **PostgreSQL**
- **Docker & Docker Compose**
- **RSpec / Rswag** (testing and documentation)

## Author

Developed by **Mário Augusto Carvalho**. (https://www.linkedin.com/in/macmario/)
