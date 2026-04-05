#!/bin/bash
set -e

echo "=== Django Polls Playwright Demo - Dev Container Setup ==="

# Install PostgreSQL
echo "Installing PostgreSQL..."
sudo apt-get update
sudo apt-get install -y postgresql postgresql-client
sudo rm -rf /var/lib/apt/lists/*

# Configure PostgreSQL to allow trust auth on localhost (before starting)
PG_VERSION=$(ls /etc/postgresql/)
PG_HBA="/etc/postgresql/${PG_VERSION}/main/pg_hba.conf"
sudo sed -i 's/^host\s\+all\s\+all\s\+127.0.0.1\/32\s\+scram-sha-256/host    all             all             127.0.0.1\/32            trust/' "$PG_HBA"

# Also listen on localhost (not just unix socket)
PG_CONF="/etc/postgresql/${PG_VERSION}/main/postgresql.conf"
sudo sed -i "s/^#listen_addresses = 'localhost'/listen_addresses = 'localhost'/" "$PG_CONF"

# Start PostgreSQL
echo "Starting PostgreSQL..."
sudo service postgresql start

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL..."
for i in {1..30}; do
  if pg_isready -h 127.0.0.1 -p 5432 > /dev/null 2>&1; then
    echo "PostgreSQL is ready"
    break
  fi
  if [ $i -eq 30 ]; then
    echo "PostgreSQL not ready after 30s"
    exit 1
  fi
  sleep 1
done

# Setup users and databases (trust auth on 127.0.0.1, no sudo needed)
echo "Setting up PostgreSQL..."
psql -U postgres -h 127.0.0.1 -c "CREATE USER demo_app_user WITH PASSWORD 'supersecret';" 2>/dev/null || true
psql -U postgres -h 127.0.0.1 -c "CREATE DATABASE django_polls_playwright_demo WITH OWNER demo_app_user;" 2>/dev/null || true
psql -U postgres -h 127.0.0.1 -c "GRANT ALL PRIVILEGES ON DATABASE django_polls_playwright_demo TO demo_app_user;" 2>/dev/null || true

psql -U postgres -h 127.0.0.1 -c "CREATE USER demo_app_tester WITH PASSWORD 'verysecret';" 2>/dev/null || true
psql -U postgres -h 127.0.0.1 -c "ALTER USER demo_app_tester CREATEDB;" 2>/dev/null || true
echo "PostgreSQL setup complete"

# Install Python dependencies
echo "Installing Python dependencies..."
pip install --upgrade pip
pip install -e .

# Run migrations
echo "Running Django migrations..."
python manage.py migrate --settings=config.settings

echo "=== Setup Complete ==="
