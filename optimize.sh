#!/bin/bash

echo "🔧 Applying memory optimizations for 4GB RAM system..."

# Set swappiness for better memory management
echo "📝 Setting swappiness to 10 (requires sudo)..."
sudo sysctl vm.swappiness=10

# Clear system cache
echo "🧹 Clearing system cache..."
sudo sync && sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'

# Docker system cleanup
echo "🐳 Cleaning up Docker resources..."
docker system prune -f

# Optimize Docker daemon settings
echo "⚙️  Docker daemon optimization recommendations:"
echo "Add to /etc/docker/daemon.json:"
echo '{'
echo '  "log-driver": "json-file",'
echo '  "log-opts": {'
echo '    "max-size": "10m",'
echo '    "max-file": "3"'
echo '  },'
echo '  "storage-driver": "overlay2"'
echo '}'

# Check current memory usage
echo ""
echo "📊 Current memory usage:"
free -h

echo ""
echo "💡 Additional optimization tips:"
echo "1. Monitor with: docker stats"
echo "2. Use smaller models: llama3.2:1b, phi3:mini"
echo "3. Close other applications when running Ollama"
echo "4. Consider adding swap space if needed"