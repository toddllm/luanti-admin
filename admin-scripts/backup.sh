#!/bin/bash
# Luanti Server Backup Script
# Creates timestamped backups of world data, mods, and configuration

BACKUP_BASE="/backup/luanti"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="$BACKUP_BASE/$TIMESTAMP"

echo "📦 Creating Luanti server backup..."
echo "📁 Backup location: $BACKUP_DIR"

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Backup world data
echo "🌍 Backing up world data..."
tar -czf "$BACKUP_DIR/worlds-backup.tar.gz" \
  -C /var/games/minetest-server/.minetest worlds/

# Backup mods
echo "🔧 Backing up mods..."
tar -czf "$BACKUP_DIR/mods-backup.tar.gz" \
  -C /var/games/minetest-server/.minetest mods/

# Backup configuration
echo "⚙️  Backing up configuration..."
cp -r /etc/minetest "$BACKUP_DIR/config-backup"

# Backup debug logs
echo "📋 Backing up debug logs..."
cp /var/games/minetest-server/.minetest/debug.txt \
  "$BACKUP_DIR/debug-backup.txt" 2>/dev/null || echo "No debug.txt found"

# Create backup manifest
cat > "$BACKUP_DIR/backup-manifest.txt" << EOF
Luanti Server Backup
Created: $(date)
Container Status: $(docker ps | grep luanti-server | awk '{print $7}' || echo "Not running")

Backup Contents:
- worlds-backup.tar.gz: World data and player data
- mods-backup.tar.gz: All server modifications  
- config-backup/: Server configuration files
- debug-backup.txt: Debug and error logs

File Sizes:
$(du -sh "$BACKUP_DIR"/* 2>/dev/null)

Total Backup Size: $(du -sh "$BACKUP_DIR" | cut -f1)
EOF

echo "✅ Backup completed!"
echo "📊 Backup size: $(du -sh "$BACKUP_DIR" | cut -f1)"
echo "📂 Location: $BACKUP_DIR"

# Cleanup old backups (keep last 10)
echo "🧹 Cleaning up old backups (keeping last 10)..."
ls -t "$BACKUP_BASE" | tail -n +11 | xargs -I {} rm -rf "$BACKUP_BASE/{}"

echo "🎯 Backup process complete!"