#!/bin/bash
# Luanti Server Admin Start Script
# This script starts the Luanti server with proper configuration

echo "🎮 Starting Luanti Server..."

# Stop any existing container
docker stop luanti-server 2>/dev/null
docker rm luanti-server 2>/dev/null

# Start the server with proper UDP and TCP port mappings
docker run -d --name luanti-server \
  -p 30000:30000/udp \
  -p 30000:30000/tcp \
  -v /var/games/minetest-server/.minetest:/var/lib/minetest/.minetest \
  -v /etc/minetest:/etc/minetest \
  luanti-server:latest --gameid minetest_game --worldname world

# Wait a moment and check status
sleep 3
if docker ps | grep -q luanti-server; then
    echo "✅ Luanti server started successfully!"
    echo "🌐 Server accessible on port 30000"
    echo "📊 Container ID: $(docker ps | grep luanti-server | cut -d' ' -f1)"
else
    echo "❌ Server failed to start. Check logs with: docker logs luanti-server"
    exit 1
fi