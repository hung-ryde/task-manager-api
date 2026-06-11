# Task Manager API

An interview demo built with Ruby 3.4.4, Rails 8.1, Grape, PostgreSQL,
ActiveModelSerializers, Pundit, service objects, RSpec, FactoryBot, and Faker.

## Setup

Prerequisites:

- Ruby 3.4.4
- PostgreSQL running locally

Configure the database using the variables from `.env.example`, or rely on the
defaults in `config/database.yml`. Rails does not automatically load `.env`
files, so export any values you need:

```bash
export DATABASE_USERNAME="$USER"
export DATABASE_PASSWORD=""
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Run checks:

```bash
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec rubocop
bundle exec brakeman
```

RSpec generates a SimpleCov report in `coverage/index.html` and fails when line
or branch coverage is not above 80%.

## Docker

Build the production image:

```bash
docker build -t task-manager-api .
```

Prepare the production database:

```bash
docker run --rm \
  -e DATABASE_URL=postgresql://postgres:postgres@host.docker.internal/task_manager_api_production \
  -e SECRET_KEY_BASE="$(openssl rand -hex 64)" \
  task-manager-api ./bin/rails db:prepare
```

Then start the API:

```bash
docker run --rm -p 3000:3000 \
  -e DATABASE_URL=postgresql://postgres:postgres@host.docker.internal/task_manager_api_production \
  -e SECRET_KEY_BASE="$(openssl rand -hex 64)" \
  task-manager-api
```

Configure the deployment platform or container orchestrator to check `GET /up`.

## Architecture

- `TaskManager::BaseAPI` owns authentication, shared helpers, serialization,
  pagination, and common error handling.
- `TaskManager::V1::API` mounts separate `UsersAPI`, `ProjectsAPI`, and
  `TasksAPI` resource classes under `/api/v1`.
- Active Record models own persistence and data validation.
- Pundit policies and scopes enforce permissions.
- Service objects perform project and task writes.
- ActiveModelSerializers define the public JSON representation.
- Static bearer tokens are stored as SHA-256 digests, never as plaintext.

The application has three domain tables: `users`, `projects`, and `tasks`.
Schema metadata tables created by Rails are not domain tables.

## Permissions

| Actor | Projects | Tasks |
| --- | --- | --- |
| Admin | View and manage all | View and manage all |
| Project owner | View and manage owned projects | View and manage tasks in owned projects |
| Task assignee | View projects containing assigned tasks | View assigned tasks and update status |
| Other member | No access | No access |

Any authenticated user can create a project and list users for assignment.

## Demo Tokens

Running `bin/rails db:seed` creates:

| User | Token |
| --- | --- |
| Admin | `demo-admin-token` |
| Project owner | `demo-owner-token` |
| Task assignee | `demo-assignee-token` |
| Unrelated user | `demo-unrelated-token` |

Use a token with every API request:

```bash
export TOKEN=demo-owner-token
export API=http://localhost:3000/api/v1
```

## Endpoints

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/users` | List users |
| `GET` | `/projects` | List accessible projects |
| `POST` | `/projects` | Create a project |
| `GET` | `/projects/:id` | Get a project |
| `PATCH` | `/projects/:id` | Update a project |
| `DELETE` | `/projects/:id` | Delete a project |
| `GET` | `/projects/:project_id/tasks` | List and filter tasks |
| `POST` | `/projects/:project_id/tasks` | Create a task |
| `GET` | `/projects/:project_id/tasks/:id` | Get a task |
| `PATCH` | `/projects/:project_id/tasks/:id` | Update a task |
| `DELETE` | `/projects/:project_id/tasks/:id` | Delete a task |
| `PATCH` | `/projects/:project_id/tasks/:id/status` | Update task status |

Collections accept `page` and `per_page`. Task collections also accept
`status` and `assignee_id`. Valid statuses are `todo`, `in_progress`, and
`done`.

## Curl Examples

List projects:

```bash
curl "$API/projects" \
  -H "Authorization: Bearer $TOKEN"
```

Create a project:

```bash
curl -X POST "$API/projects" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"project":{"name":"Launch API","description":"Interview demo"}}'
```

Create an assigned task:

```bash
curl -X POST "$API/projects/1/tasks" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"task":{"title":"Write request specs","assignee_id":3,"status":"todo"}}'
```

Update status as the assignee:

```bash
curl -X PATCH "$API/projects/1/tasks/1/status" \
  -H "Authorization: Bearer demo-assignee-token" \
  -H "Content-Type: application/json" \
  -d '{"status":"done"}'
```

Successful responses use a `data` envelope. Collections include pagination
under `meta`. Errors return a stable `error` code plus a message or structured
validation errors.
