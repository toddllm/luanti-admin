# Luanti Server Administration Repository

This repository contains the complete Luanti (Minetest) server setup with Docker configuration, administrative tools, and documentation.

## 🎯 Quick Start

```bash
# Build the Docker image
docker build -t luanti-server:latest .

# Start the server
./admin-scripts/start-server.sh

# Create a backup
./admin-scripts/backup.sh
```

## 📁 Repository Structure

```
luanti/
├── Dockerfile              # Docker image configuration
├── games/                  # Game modules (minetest_game included)
├── docs/                   # Administrative documentation
│   ├── LUANTI_SERVER_ADMIN_GUIDE.md
│   └── LUANTI_MIGRATION_PLAN.md
├── admin-scripts/          # Management scripts
│   ├── start-server.sh     # Server startup script
│   └── backup.sh           # Backup automation script
├── src/                    # Luanti source code
├── builtin/                # Core game functionality
└── README.md               # This file
```

## 🚀 Server Features

- **Luanti 5.14.0-dev**: Latest development version with modern APIs
- **Docker Containerized**: Easy deployment and management
- **Official PlayerAnim Mod**: Professional animation system
- **Complete Game Support**: minetest_game included
- **Automatic Backups**: Scripted backup system
- **User Data Preserved**: All accounts and world data migrated

## 🔧 Administration

### Current Configuration
- **Port**: 30000 (UDP/TCP)
- **World**: `/var/games/minetest-server/.minetest/worlds/world`
- **Config**: `/etc/minetest/minetest.conf`
- **Container**: `luanti-server`

### Users
- Chelsea ✅
- Dev ✅
- Toby ✅
- ToddLLM ✅

### Key Management Commands

```bash
# Server Management
docker ps                           # Check server status
docker logs luanti-server           # View server logs
docker stop luanti-server           # Stop server
docker start luanti-server          # Start existing container

# Backup & Maintenance
./admin-scripts/backup.sh           # Create full backup
ls /backup/luanti/                   # List available backups

# Docker Management
docker build -t luanti-server:latest . # Rebuild image
docker system prune                 # Clean unused containers/images
```

## 📚 Documentation

- **[Admin Guide](docs/LUANTI_SERVER_ADMIN_GUIDE.md)**: Complete server administration
- **[Migration Plan](docs/LUANTI_MIGRATION_PLAN.md)**: Upgrade procedures and rollback

## 🛠️ Recent Upgrades

### ✅ Completed (Sep 2025)
- Upgraded from legacy Minetest to Luanti 5.14.0-dev
- Fixed bone animation API compatibility issues
- Replaced custom animation mod with official playeranim
- Added minetest_game support to Docker image
- Migrated all user accounts and world data
- Created comprehensive backup system

### Key Fixes
- **Bone Animation Bug**: ✅ Fixed foot/knee positioning with modern APIs
- **Game Support**: ✅ Added minetest_game to resolve "Game not found" errors
- **Network Connectivity**: ✅ Fixed UDP port mapping for client connections
- **Mod Dependencies**: ✅ Resolved petz/kitz dependency conflicts

## 🔒 Security Notes

- Server configured for LAN gaming (`server_announce = false`)
- Admin privileges configured for user 'admin'
- Regular backups recommended before major changes
- Container runs as non-root user (minetest:minetest)

## 📝 Support

For issues or questions:
1. Check server logs: `docker logs luanti-server`
2. Review admin documentation in `docs/`
3. Verify container status: `docker ps`

---

**Server Status**: ✅ Running and operational
**Last Updated**: September 2025
**Version**: Luanti 5.14.0-dev