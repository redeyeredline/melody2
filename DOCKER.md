# Meloday 2.0 - Docker Deployment

This is a Dockerized version of Meloday 2.0, an intelligent Plex playlist creator.

## Features

- Automatically creates intelligent playlists based on your listening history
- Runs on a schedule (every hour by default)
- Sonic similarity analysis for smooth playlist flow
- Time-period based playlist generation
- Rating-based filtering
- Source playlist support

## Setup Instructions

### 1. Configure Meloday

Edit `config.yml` with your Plex server details:

```yaml
plex:
  url: "http://YOUR_PLEX_IP:32400"  # Your Plex server URL
  token: "YOUR_PLEX_TOKEN"           # Your Plex authentication token
  music_library: "Music"             # Your music library name
```

#### Getting Your Plex Token

1. Log in to your Plex Web App
2. Click on any music album to view tracks
3. Click the three dots (⋮) next to a track
4. Select "Get Info"
5. Scroll down and click "View XML"
6. Find `X-Plex-Token=` in the URL - that's your token

### 2. Deploy with Docker Compose

The service is already configured in `docker-compose.full.yaml`. Simply run:

```bash
docker-compose -f docker-compose.full.yaml up -d meloday
```

Or to rebuild after changes:

```bash
docker-compose -f docker-compose.full.yaml up -d --build meloday
```

### 3. View Logs

```bash
docker logs -f meloday
```

Or view the internal log:

```bash
docker exec meloday cat /var/log/meloday.log
```

## Configuration Options

The `config.yml` file provides extensive customization:

- **exclude_played_days**: Skip tracks played in the last X days
- **history_lookback_days**: Days of listening history to analyze
- **max_tracks**: Maximum tracks in a playlist
- **min_rating**: Minimum ratings for tracks/albums/artists
- **historical_ratio**: Percentage of tracks from listening history
- **sonic_similar_limit**: Number of similar tracks to fetch per reference
- **use_time_periods**: Enable/disable time-based filtering
- **source_playlist**: Optionally source tracks from a specific playlist

## Scheduling

By default, Meloday runs every hour via cron. To change the schedule:

1. Modify the Dockerfile's cron expression
2. Rebuild the container

Cron format: `minute hour day month weekday`
- Every hour: `0 * * * *`
- Every 30 minutes: `*/30 * * * *`
- Every 6 hours: `0 */6 * * *`
- Daily at 3 AM: `0 3 * * *`

## Troubleshooting

### Container won't start
- Check Plex URL and token in config.yml
- Ensure Plex container is running
- Verify music library name is correct

### No playlists created
- Check logs: `docker logs meloday`
- Verify you have listening history in Plex
- Ensure ratings/filters aren't too restrictive

### Permission errors
- Check volume mount permissions
- Ensure config.yml is readable

## Original Project

This is based on [Meloday 2.0 by Jimbo484](https://github.com/Jimbo484/Meloday-2.0), which is an updated version of the intelligent playlist creator by trackstarter.

