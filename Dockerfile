FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY . .

# Create a script to run meloday on a schedule using cron
RUN apt-get update && apt-get install -y cron && rm -rf /var/lib/apt/lists/*

# Create cron job to run every hour
RUN echo "0 * * * * cd /app && python3 -u meloday.py >> /var/log/meloday.log 2>&1" > /etc/cron.d/meloday-cron && \
    chmod 0644 /etc/cron.d/meloday-cron && \
    crontab /etc/cron.d/meloday-cron && \
    touch /var/log/meloday.log

# Create entrypoint script
RUN echo '#!/bin/bash\n\
echo "Starting Meloday cron service..."\n\
echo "Meloday will run every hour to create/update playlists based on your listening habits"\n\
echo "Logs can be found at /var/log/meloday.log"\n\
echo ""\n\
# Check if config exists in /config volume, if not copy the default\n\
if [ ! -f /config/config.yml ]; then\n\
  echo "No config found, copying default config.yml to /config/"\n\
  cp /app/config.yml /config/config.yml\n\
  echo "Please edit /config/config.yml with your Plex credentials"\n\
fi\n\
# Create symlink to use config from /config volume\n\
ln -sf /config/config.yml /app/config.yml\n\
echo ""\n\
echo "Running initial playlist creation..."\n\
python3 -u /app/meloday.py 2>&1 | tee /var/log/meloday.log\n\
echo ""\n\
echo "Starting cron for hourly updates..."\n\
cron && tail -f /var/log/meloday.log' > /entrypoint.sh && \
    chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]

