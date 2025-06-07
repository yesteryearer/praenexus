#!/bin/bash

echo "🔥 DESTROYING ALL DATABASE DATA AND CONTAINERS 🔥"
echo "This will delete ALL data permanently!"
echo ""

PROJECT_NAME=$(basename $(pwd))

echo "Stopping and removing everything defined in docker-compose..."
docker-compose down -v --remove-orphans

echo "Looking for project volumes..."
docker volume ls | grep -E "(${PROJECT_NAME}_|praenexus)" | awk '{print $2}' | while read vol; do
    echo "Removing volume: $vol"
    docker volume rm "$vol" -f 2>/dev/null || true
done

echo "Removing postgres volume explicitly..."
docker volume rm ${PROJECT_NAME}_postgres_data 2>/dev/null || true
docker volume rm postgres_data 2>/dev/null || true
docker volume rm praenexus_postgres_data 2>/dev/null || true

echo "Removing dangling volumes..."
docker volume prune -f

echo "Removing any dangling containers..."
docker container prune -f

echo "Removing stale and dangling images..."
docker image prune -a -f

echo "Cleaning docker system..."
docker system prune -f --volumes

echo "Cleaning build cache..."
docker builder prune -af

echo "Removing all build cache..."
rm -rf ~/.docker/buildx

echo ""
echo "✅ DESTRUCTION COMPLETE!"
echo "Everything has been obliterated. You can now run:"
echo "docker-compose up -d"
echo ""