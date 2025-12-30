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
RUN echo "0 * * * * cd /app && python meloday.py >> /var/log/meloday.log 2>&1" > /etc/cron.d/meloday-cron && \
    chmod 0644 /etc/cron.d/meloday-cron && \
    crontab /etc/cron.d/meloday-cron && \
    touch /var/log/meloday.log

# Create entrypoint script
RUN echo '#!/bin/bash\n\
echo "Starting Meloday cron service..."\n\
echo "Meloday will run every hour to create/update playlists based on your listening habits"\n\
echo "Logs can be found at /var/log/meloday.log"\n\
cron && tail -f /var/log/meloday.log' > /entrypoint.sh && \
    chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]

