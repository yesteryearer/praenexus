#!/bin/bash

echo "🔥 DESTROYING ALL DATABASE DATA AND CONTAINERS 🔥"
echo "This will delete ALL data permanently!"
echo ""

# Stop and remove all containers
echo "Stopping containers..."
docker-compose down

# Remove containers with force
echo "Removing containers..."
docker-compose rm -f

# Remove ALL volumes (not just project-specific ones)
echo "Removing all volumes..."
docker volume prune -f

# Remove the specific postgres volume if it exists
echo "Removing postgres volume..."
docker volume rm praenexus_postgres_data 2>/dev/null || true
docker volume rm $(docker-compose config --volumes) 2>/dev/null || true

# Remove any dangling containers
echo "Removing any dangling containers..."
docker container prune -f

# Remove any postgres images (optional - uncomment if you want to redownload)
# echo "Removing postgres images..."
# docker image rm postgres:15 2>/dev/null || true

# Clean docker system
echo "Cleaning docker system..."
docker system prune -f

echo ""
echo "✅ DESTRUCTION COMPLETE!"
echo "Everything has been obliterated. You can now run:"
echo "docker-compose up -d"
echo ""