# Luanti Server Administration Guide

## Overview
This document provides a comprehensive guide for administering the Luanti (formerly Minetest) server running in Docker containers.

## Current Setup

### Docker Configuration
- **Image**: `luanti-server:latest` (custom built)
- **Container Name**: `luanti-server`
- **Port**: 30000 (UDP/TCP)
- **Volume Mounts**:
  - `/var/games/minetest-server/.minetest` → `/var/lib/minetest/.minetest` (world data, mods)
  - `/etc/minetest` → `/etc/minetest` (configuration files)

### Directory Structure
```
/var/games/minetest-server/.minetest/
├── debug.txt                 # Server debug logs
├── mods/                    # Server mods directory
└── worlds/
    ├── world/               # Active world
    └── world_backup_*       # World backups

/etc/minetest/
├── minetest.conf           # Main server configuration
└── minetest.conf.backup    # Configuration backup
```

## Recent Changes Made

### 1. Docker Environment Cleanup
- **Removed unused containers**: Stopped and removed old containers (TensorFlow, PyTorch, VLLM, etc.)
- **Image cleanup**: Removed unused Docker images (~60GB freed)
- **Preserved**: Only Luanti server container and Alpine base image

### 2. Luanti Server Rebuild
- **Issue Identified**: Original Docker image missing `minetest_game` 
- **Solution**: Modified Dockerfile to include games directory
- **Added**: `minetest_game` cloned from official repository
- **Status**: Currently rebuilding Docker image with game support

### 3. Configuration Analysis
Current server configuration (`/etc/minetest/minetest.conf`):
```ini
server_name = Luanti Server
server_description = Private Luanti server for LAN gaming
server_announce = false
port = 30000
bind_address = 0.0.0.0
creative_mode = false
enable_damage = true
default_game = minetest_game
max_users = 16
default_privs = interact, shout
motd = Welcome to Luanti Server!
name = admin
map-dir = /var/games/minetest-server/.minetest/worlds/world
```

## Docker Commands Reference

### Start Server
```bash
sudo docker run -d --name luanti-server -p 30000:30000 \
  -v /var/games/minetest-server/.minetest:/var/lib/minetest/.minetest \
  -v /etc/minetest:/etc/minetest \
  luanti-server:latest --gameid minetest_game --worldname world
```

### Stop Server
```bash
docker stop luanti-server
```

### View Logs
```bash
docker logs luanti-server
docker logs -f luanti-server  # Follow logs in real-time
```

### Container Management
```bash
docker ps                    # List running containers
docker ps -a                 # List all containers
docker rm luanti-server      # Remove stopped container
```

### Check Server Status
```bash
docker ps | grep luanti-server
```

## Troubleshooting Common Issues

### 1. "Game not found" Error
**Symptoms**: Server exits with "Game 'minetest_game' not found"
**Solution**: Rebuild Docker image with games directory included (currently in progress)

### 2. "No world specified" Error
**Symptoms**: Server exits asking for world specification
**Solution**: Add `--worldname world` parameter to docker run command

### 3. Permission Issues
**Symptoms**: Cannot access mounted volumes
**Solution**: Check volume permissions:
```bash
sudo chown -R Debian-minetest:games /var/games/minetest-server/.minetest
sudo chmod -R 775 /var/games/minetest-server/.minetest
```

### 4. Port Already in Use
**Symptoms**: Cannot bind to port 30000
**Solution**: Check for existing containers:
```bash
docker ps -a | grep 30000
docker rm conflicting-container
```

## Data Backup Procedures

### World Data Backup
```bash
# Create timestamped backup
sudo tar -czf "/backup/luanti-world-$(date +%Y%m%d_%H%M%S).tar.gz" \
  -C /var/games/minetest-server/.minetest worlds/

# Daily backup script (add to cron)
#!/bin/bash
BACKUP_DIR="/backup/luanti"
mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/world-$(date +%Y%m%d).tar.gz" \
  -C /var/games/minetest-server/.minetest worlds/
# Keep only last 30 days
find "$BACKUP_DIR" -name "world-*.tar.gz" -mtime +30 -delete
```

### Configuration Backup
```bash
sudo cp /etc/minetest/minetest.conf "/backup/minetest.conf.$(date +%Y%m%d)"
```

## Monitoring

### Log Monitoring
```bash
# View recent debug logs
tail -f /var/games/minetest-server/.minetest/debug.txt

# Monitor container logs
docker logs -f luanti-server
```

### Resource Usage
```bash
docker stats luanti-server
```

### Network Connectivity Test
```bash
# Test server connectivity (from client machine)
telnet server-ip 30000
```

## Next Steps

1. **Complete Docker Rebuild**: Wait for current build to finish
2. **Data Migration**: Plan migration from previous server version
3. **Testing**: Verify new container works with existing world
4. **Monitoring Setup**: Implement automated monitoring and alerts
5. **Backup Automation**: Set up automated backup scripts

## Security Considerations

- Server is configured for LAN gaming (`server_announce = false`)
- Default admin privileges configured
- Consider firewall rules for port 30000
- Regular backups essential for data protection

## Support Information

- **Luanti Documentation**: https://wiki.luanti.org/
- **Docker Commands**: See commands reference above
- **Configuration**: `/etc/minetest/minetest.conf`
- **Log Files**: `/var/games/minetest-server/.minetest/debug.txt`

---
*Document created: $(date)*
*Last updated: $(date)*