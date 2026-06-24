#!/bin/bash -x
set -e

# Remove old container if it exists
docker stop nginx-cont 2>/dev/null || true
docker rm nginx-cont 2>/dev/null || true

# Build image
docker build -f ./nginx/dockerfile -t devops/nginx-server ./nginx

# Create and run container
docker run -d --name nginx-cont -p 54321:80 \
  --restart unless-stopped \
  devops/nginx-server

# Check result
docker ps -a
sleep 5
curl 127.0.0.1:54321
docker logs -n 10 nginx-cont
