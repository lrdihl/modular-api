#!/bin/sh
set -e

# Remove a potentially pre-existing server.pid for Rails.
rm -f /app/tmp/pids/server.pid

echo "Running migrations..."
bundle exec rails db:migrate

# Start Server
echo "Starting rails server..."
exec bundle exec rails server -b 0.0.0.0
