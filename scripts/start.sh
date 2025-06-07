#!/bin/bash

echo "Starting services..."
docker-compose up -d

echo ""
echo "✅ Services started in background"
echo ""
echo "View logs: docker-compose logs -f"
echo "Stop all: docker-compose down"
echo ""