# Production-Ready Server Monitoring Stack

A comprehensive Docker Compose-based monitoring stack for Ubuntu 22.04+ featuring Prometheus, Grafana, Node Exporter, and Nginx reverse proxy.

## Project Overview

This stack provides:
- **Prometheus**: Time-series database and monitoring engine with 15-day retention
- **Grafana**: Visualization and dashboarding platform
- **Node Exporter**: Hardware and OS metrics collector
- **Nginx**: Reverse proxy with TLS support and optional basic authentication

All services run on a private Docker bridge network with only Nginx exposed to the host. Prometheus and Grafana bind exclusively to `127.0.0.1`.

## Prerequisites

- **Docker**: 20.10+ ([Install](https://docs.docker.com/engine/install/ubuntu/))
- **Docker Compose**: 1.29+ ([Install](https://docs.docker.com/compose/install/))
- **curl**: For Prometheus reload operations
- **nginx** (optional): For local Nginx config testing
- **certbot** (optional): For TLS certificate automation

Install on Ubuntu 22.04+:
```bash
sudo apt-get update
sudo apt-get install -y docker.io docker-compose curl ufw
sudo usermod -aG docker $USER
newgrp docker
```

## Quick Start

1. **Clone or navigate to the monitoring directory:**
   ```bash
   cd monitoring
   ```

2. **Create the environment file from the example:**
   ```bash
   cp .env.example .env
   ```

3. **Edit `.env` and set a strong admin password:**
   ```bash
   nano .env
   # Change GF_SECURITY_ADMIN_PASSWORD to a strong value
   ```

4. **Start the stack:**
   ```bash
   make up
   ```

5. **Verify all services are running:**
   ```bash
   make ps
   ```

## Make Targets Reference

| Target | Description |
|--------|-------------|
| `make up` | Start all containers in the background |
| `make down` | Stop all running containers |
| `make restart` | Restart all containers |
| `make logs` | Follow real-time container logs |
| `make ps` | List running containers and their status |
| `make pull` | Pull latest images from Docker registries |
| `make reload-prometheus` | Reload Prometheus config without downtime |
| `make clean` | Stop containers and remove all volumes (⚠️ data loss!) |

## Firewall Setup (UFW)

Configure UFW to allow only necessary traffic:

```bash
# Reset firewall (be careful on production systems!)
sudo ufw reset

# Set default policies
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Allow SSH
sudo ufw allow 22/tcp

# Allow HTTP (Nginx only exposes this to the host)
sudo ufw allow 80/tcp

# Allow HTTPS
sudo ufw allow 443/tcp

# Enable firewall
sudo ufw enable

# Verify rules
sudo ufw status numbered
```

For remote access to monitoring dashboards (not recommended for production without VPN/bastion):
```bash
# From specific IPs only:
sudo ufw allow from 192.168.1.100 to any port 80 proto tcp
sudo ufw allow from 192.168.1.100 to any port 443 proto tcp
```

## Post-Deployment Setup

### 1. Access Grafana

- **URL**: http://localhost:3000
- **Username**: `admin` (or value from `.env`)
- **Password**: The value from `GF_SECURITY_ADMIN_PASSWORD` in `.env`

### 2. Verify Prometheus Datasource

The Prometheus datasource is automatically provisioned on startup:
- Navigate to **Configuration** → **Data Sources**
- Verify "Prometheus" is listed and marked as default
- Click it and verify the HTTP status shows "200 OK"

### 3. Import Node Exporter Dashboard

Import the popular Node Exporter Full dashboard:

1. In Grafana, click **Dashboards** → **Import**
2. Enter dashboard ID: **1860**
3. Select "Prometheus" as the datasource
4. Click **Import**

You should now see comprehensive node metrics.

## Useful Maintenance Commands

### View stack logs
```bash
# All services
docker compose logs -f

# Single service
docker compose logs -f prometheus
docker compose logs -f grafana
docker compose logs -f node_exporter
```

### Check Prometheus targets
```bash
curl http://localhost:9090/api/v1/targets
```

### Check stored metrics
```bash
curl http://localhost:9090/api/v1/label/__name__/values
```

### Restart a single service
```bash
docker compose restart prometheus
docker compose restart grafana
```

### View container resource usage
```bash
docker stats
```

### Backup Grafana data
```bash
docker compose exec grafana tar czf /tmp/grafana-backup.tar.gz /var/lib/grafana
docker cp grafana:/tmp/grafana-backup.tar.gz ./grafana-backup.tar.gz
```

## TLS/HTTPS Setup

To enable HTTPS with Let's Encrypt:

```bash
# Make the setup script executable
chmod +x ./nginx/setup-tls.sh

# Run with your domain
./nginx/setup-tls.sh yourdomain.com

# Restart Nginx to apply changes
docker compose restart nginx
```

This script installs certbot and automatically configures Nginx with TLS.

## Security Considerations

- ⚠️ **Always change the default Grafana admin password** before deployment
- Prometheus and Grafana bind to `127.0.0.1` — access only through Nginx or SSH tunnel
- Enable UFW firewall rules
- Configure Nginx basic authentication (see `nginx/grafana.conf` comments)
- Use TLS in production
- Regularly backup Grafana data
- Monitor disk space for time-series data (/var/lib/docker/volumes/prometheus_data)

## Troubleshooting

**Containers not starting?**
```bash
docker compose logs
docker compose ps
```

**Port already in use?**
```bash
sudo lsof -i :3000
sudo lsof -i :9090
sudo lsof -i :80
```

**Prometheus not scraping metrics?**
```bash
curl http://localhost:9090/api/v1/targets | python3 -m json.tool
```

**Grafana datasource connection failed?**
```bash
docker compose exec grafana curl -v http://prometheus:9090
```

## Architecture

```
┌─────────────────────────────────────────────────┐
│         Host System (Ubuntu 22.04+)             │
│  127.0.0.1:80 → Nginx → Grafana (Docker)        │
│  127.0.0.1:9090 → Prometheus (Docker)           │
└─────────────────────────────────────────────────┘
                    │
         ┌──────────┴──────────┐
         │                     │
    ┌────▼────┐        ┌──────▼───┐
    │Prometheus│       │ Grafana   │
    │:9090     │◄──────│:3000      │
    └────┬─────┘       └──────┬────┘
         │                     │
         │ scrapes             │ visualizes
         │                     │
    ┌────▼──────────────────────────┐
    │Node Exporter:9100             │
    │(internal Docker network only) │
    └───────────────────────────────┘
```

## License

MIT

## Support

For issues or questions:
1. Check logs: `make logs`
2. Verify compose syntax: `docker compose config`
3. Check service health: `make ps`
