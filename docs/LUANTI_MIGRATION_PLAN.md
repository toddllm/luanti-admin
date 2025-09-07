# Luanti Server Migration Plan

## Overview
This document outlines the migration strategy for updating the Luanti server to the new Docker image with proper game support while preserving all existing data.

## Pre-Migration Assessment

### Current Data Locations
```
/var/games/minetest-server/.minetest/
├── debug.txt (253KB) - Current debug logs
├── mods/ (21 directories) - Server modifications
└── worlds/
    ├── world/ - Active world data
    └── world_backup_20250903_175330/ - Previous backup

/etc/minetest/
├── minetest.conf - Current configuration
└── minetest.conf.backup - Configuration backup from Aug 3
```

### Data Sizes and Timestamps
- **World Directory**: Last modified Sep 6 20:22
- **Mods Directory**: Last modified Sep 6 20:12  
- **Debug Log**: 253KB, last updated Sep 6 20:36
- **Config**: Last modified Sep 3 17:55

## Migration Steps

### Phase 1: Pre-Migration Backup
```bash
# Create migration backup directory
sudo mkdir -p /backup/luanti-migration/$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backup/luanti-migration/$(date +%Y%m%d_%H%M%S)"

# Backup world data
sudo tar -czf "$BACKUP_DIR/worlds-backup.tar.gz" \
  -C /var/games/minetest-server/.minetest worlds/

# Backup mods
sudo tar -czf "$BACKUP_DIR/mods-backup.tar.gz" \
  -C /var/games/minetest-server/.minetest mods/

# Backup configuration
sudo cp -r /etc/minetest "$BACKUP_DIR/config-backup"

# Backup debug logs
sudo cp /var/games/minetest-server/.minetest/debug.txt \
  "$BACKUP_DIR/debug-backup.txt"

# Create backup manifest
sudo bash -c "cat > '$BACKUP_DIR/backup-manifest.txt' << EOF
Luanti Server Migration Backup
Created: $(date)
Source Directories:
- /var/games/minetest-server/.minetest/worlds/ → worlds-backup.tar.gz
- /var/games/minetest-server/.minetest/mods/ → mods-backup.tar.gz  
- /etc/minetest/ → config-backup/
- debug.txt → debug-backup.txt

File Sizes:
$(du -sh $BACKUP_DIR/*)
EOF"
```

### Phase 2: Stop Current Server
```bash
# Stop current container
docker stop luanti-server 2>/dev/null || true
docker rm luanti-server 2>/dev/null || true

# Verify no processes using port 30000
sudo netstat -tulnp | grep :30000
```

### Phase 3: Data Validation
```bash
# Verify backup integrity
cd "$BACKUP_DIR"
tar -tzf worlds-backup.tar.gz | head -10
tar -tzf mods-backup.tar.gz | head -10

# Check configuration files
grep -E "(server_name|port|default_game)" config-backup/minetest.conf
```

### Phase 4: Deploy New Image
```bash
# Wait for new Docker image build to complete
docker images | grep luanti-server

# Start new container with existing data mounts
sudo docker run -d --name luanti-server -p 30000:30000 \
  -v /var/games/minetest-server/.minetest:/var/lib/minetest/.minetest \
  -v /etc/minetest:/etc/minetest \
  luanti-server:latest --gameid minetest_game --worldname world

# Monitor startup logs
docker logs -f luanti-server
```

### Phase 5: Post-Migration Verification
```bash
# Check container status
docker ps | grep luanti-server

# Verify world data accessibility
docker exec luanti-server ls -la /var/lib/minetest/.minetest/worlds/

# Check game availability
docker exec luanti-server ls -la /usr/local/share/luanti/games/

# Test server connectivity
telnet localhost 30000 &
sleep 2
kill %1 2>/dev/null
```

## Data Preservation Strategy

### Critical Data Components

1. **Player Data**
   - Location: `/var/games/minetest-server/.minetest/worlds/world/players/`
   - Contains: Player inventories, positions, privileges
   - **Action**: No changes needed - preserved via volume mount

2. **World Data**
   - Location: `/var/games/minetest-server/.minetest/worlds/world/map.sqlite`
   - Contains: World blocks, structures, terrain
   - **Action**: Direct preservation via volume mount

3. **Server Configuration**
   - Location: `/etc/minetest/minetest.conf`
   - Contains: Server settings, privileges, game rules
   - **Action**: May need updates for new Docker image

4. **Mods Data**
   - Location: `/var/games/minetest-server/.minetest/mods/`
   - Contains: 21 custom server modifications
   - **Action**: Verify compatibility with new image

### Configuration Migration

#### Required Configuration Updates
```ini
# These settings may need adjustment for new image:
default_game = minetest_game  # Ensure this matches available games
gameid = minetest_game        # May be specified via command line instead

# Network settings (should remain unchanged):
port = 30000
bind_address = 0.0.0.0

# World path (verify after migration):
map-dir = /var/lib/minetest/.minetest/worlds/world
```

#### New Docker Command Parameters
```bash
# Old command (not working):
docker run -d --name luanti-server -p 30000:30000 \
  -v /var/games/minetest-server/.minetest:/var/lib/minetest/.minetest \
  -v /etc/minetest:/etc/minetest \
  luanti-server:latest

# New command (with game specification):
docker run -d --name luanti-server -p 30000:30000 \
  -v /var/games/minetest-server/.minetest:/var/lib/minetest/.minetest \
  -v /etc/minetest:/etc/minetest \
  luanti-server:latest --gameid minetest_game --worldname world
```

## Rollback Plan

### If Migration Fails
```bash
# Stop new container
docker stop luanti-server
docker rm luanti-server

# Restore from backup if needed
BACKUP_DIR="/backup/luanti-migration/[TIMESTAMP]"
sudo rm -rf /var/games/minetest-server/.minetest/worlds/
sudo rm -rf /var/games/minetest-server/.minetest/mods/
sudo rm -rf /etc/minetest/*

# Restore data
cd /var/games/minetest-server/.minetest/
sudo tar -xzf "$BACKUP_DIR/worlds-backup.tar.gz"
sudo tar -xzf "$BACKUP_DIR/mods-backup.tar.gz" 
sudo cp -r "$BACKUP_DIR/config-backup/"* /etc/minetest/

# Restore permissions
sudo chown -R Debian-minetest:games /var/games/minetest-server/.minetest
sudo chmod -R 775 /var/games/minetest-server/.minetest

# Use previous Docker image if available
docker images | grep luanti-server
# If old image exists, start with that
```

## Timeline

1. **Backup Creation**: 5 minutes
2. **Container Stop**: 1 minute  
3. **Image Deployment**: 2 minutes (after build completes)
4. **Verification**: 5 minutes
5. **Total Downtime**: ~8 minutes

## Risk Assessment

### Low Risk
- ✅ World data preservation (volume mounts)
- ✅ Configuration preservation (separate mount)
- ✅ Full backups available

### Medium Risk  
- ⚠️ Mod compatibility with new image
- ⚠️ Docker image build success
- ⚠️ Game specification parameters

### Mitigation
- Complete backup before migration
- Rollback plan documented
- Test in development environment first (if available)

## Success Criteria

✅ **Migration Successful If:**
1. Container starts without errors
2. Players can connect to server
3. Existing world loads correctly
4. Player inventories/progress preserved
5. Mods function properly
6. Server performance maintained

## Next Steps After Migration

1. **Player Notification**: Inform players of brief maintenance window
2. **Monitoring**: Watch debug logs for first 24 hours
3. **Performance Testing**: Verify server performance under load
4. **Backup Schedule**: Implement automated backup routine
5. **Documentation Update**: Update admin guide with final configuration

---
*Migration Plan Created: $(date)*
*Status: Ready for execution after Docker build completion*