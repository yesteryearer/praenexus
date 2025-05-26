#!/bin/bash

echo "Building backend with no cache..."
docker-compose build --no-cache backend

echo "Starting services..."
docker-compose up


