# Dev Container Setup

This directory contains the dev container configuration for Django Polls Playwright Demo.

## Files

- **devcontainer.json** - Main dev container configuration for VS Code
- **Dockerfile** - Optional custom Dockerfile for building container images
- **post-create.sh** - Post-creation script that sets up the environment
- **README.md** - This documentation

## Standalone Usage (Local Development)

### Using VS Code Dev Containers

1. Ensure you have VS Code and the Remote Containers extension installed
2. Open this project in VS Code
3. Use Command Palette: "Dev Containers: Reopen in Container"
4. The container will be created and the post-create script will run automatically

The devcontainer.json includes:
- Python 3.12 base image
- PostgreSQL 16 feature
- Python extensions (Pylance, Ruff)
- Automatic environment setup via post-create.sh

### Running the Application

Inside the container:

```bash
# Run development server
python manage.py runserver

# Run tests with Playwright headless
pytest

# Run tests with visible browser
pytest --headed --slowmo 2000
```

## Environment Variables

The dev container sets:
- `PYTHONUNBUFFERED=1` - For real-time Python output

## Database Setup

PostgreSQL is included as a feature. The post-create script automatically:

1. Creates `demo_app_user` with password `supersecret`
2. Creates the `django_polls_playwright_demo` database
3. Creates `demo_app_tester` user for running tests
4. Runs Django migrations

### Manual Database Access

From within the container:

```bash
# Connect as demo_app_user
psql -h localhost -U demo_app_user -d django_polls_playwright_demo

# Connect as postgres admin
psql -h localhost -U postgres
```

## Troubleshooting

### PostgreSQL Connection Issues

If you get connection refused errors:

1. Ensure PostgreSQL feature started: `pg_isready -h localhost`
2. Wait a few seconds after container creation
3. Check logs: `docker logs <container-name>`

### Playwright Issues

If Playwright browsers aren't found:

```bash
playwright install
```

### Port Already in Use

If port 8000 is already in use locally, VS Code will auto-forward to another port. Check the port forwarding panel.

## Extension Recommendations

The dev container automatically installs:
- Python extension
- Pylance (type checking)
- Ruff (linting/formatting)
- JSON support

Additional useful extensions:
- Python Debugger
- REST Client
