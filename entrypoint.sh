#!/bin/bash

# Create logs directory if it doesn't exist
mkdir -p /app/logs

# Copy example config if .env doesn't exist
if [ ! -f /app/config/.env ]; then
    echo "=========================================="
    echo "No config found. Creating from example..."
    echo "=========================================="
    mkdir -p /app/config
    cp /app/.env.example /app/config/.env
    echo "Config created at: /app/config/.env"
    echo ""
    echo "IMPORTANT: Please edit the config file with your settings:"
    echo "  Edit ./config/.env on your host machine"
    echo ""
    echo "Then restart the container:"
    echo "  docker compose restart"
    echo "=========================================="
    exit 0
fi

# Set default schedule if not provided (default: 2:00 AM daily)
SCHEDULE="${CRON_SCHEDULE:-0 2 * * *}"

# Add cron job (Python's TimedRotatingFileHandler writes the log file;
# stdout is captured by Docker logs)
echo "$SCHEDULE cd /app && /usr/local/bin/python /app/similarr.py 2>&1" > /etc/cron.d/similarr-cron
chmod 0644 /etc/cron.d/similarr-cron
crontab /etc/cron.d/similarr-cron

# Start cron in background
cron

# Ensure log file exists and tail it to stdout
touch /app/logs/similarr.log
echo "similarr container started - cron schedule: $SCHEDULE"
echo "Log file: /app/logs/similarr.log (rotates daily, keeps 5)"
echo "View logs with: docker logs similarr"
echo "Manual run: docker exec -it similarr python /app/similarr.py"
echo ""

# Keep the container alive (logs flow to Docker via Python's StreamHandler)
tail -F /app/logs/similarr.log