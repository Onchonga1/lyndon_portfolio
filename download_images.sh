#!/bin/bash

# Create images directory
mkdir -p static/images

# Download sample background images (using placeholders - replace with your own images)
echo "Downloading sample images..."
curl -s -o static/images/background.jpg "https://images.unsplash.com/photo-1517077304055-6e89abbf09b0?w=1920&q=80" || true
curl -s -o static/images/tech-bg.jpg "https://images.unsplash.com/photo-1518709268805-4e9042af2176?w=1920&q=80" || true
curl -s -o static/images/hero-bg.jpg "https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=1920&q=80" || true

echo "Images downloaded (or placeholders created)"
