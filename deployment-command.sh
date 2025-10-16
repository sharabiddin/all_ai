#!/bin/bash

echo "🌐 Starting Ollama deployment from GitHub..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    print_warning "Running as root user"
else
    print_status "Running as non-root user"
fi

# Update system
print_status "Updating system packages..."
sudo apt update

# Install required packages
print_status "Installing required packages..."
sudo apt install -y git curl docker.io docker-compose

# Start and enable docker
print_status "Starting Docker service..."
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker $USER

# Clone or update repository
if [ -d "/opt/ollama-docker" ]; then
  print_status "📦 Updating existing repository..."
  cd /opt/ollama-docker
  git pull origin main
else
  print_status "📥 Cloning repository..."
  sudo git clone https://github.com/sharabiddin/all_ai.git /opt/ollama-docker
  sudo chown -R $USER:$USER /opt/ollama-docker
  cd /opt/ollama-docker
fi

# Make scripts executable
chmod +x *.sh

# Create models directory
mkdir -p ./models

# Stop existing services
print_status "Stopping existing services..."
docker-compose down 2>/dev/null || true

# Start services
print_status "🚀 Starting Ollama services..."
docker-compose up -d

# Wait for services
print_status "⏳ Waiting for services to start..."
sleep 45

# Check status
print_status "📊 Service Status:"
docker ps

# Get server IP
SERVER_IP=$(hostname -I | awk '{print $1}')
if [[ "$SERVER_IP" == *":"* ]]; then
  URL_FORMAT="[$SERVER_IP]"
else
  URL_FORMAT="$SERVER_IP"
fi

print_status "✅ Deployment completed!"
print_status "🌐 Access points:"
echo "   • API: http://$URL_FORMAT:11434"
echo "   • Web UI: http://$URL_FORMAT:8080"

# Test API
print_status "🧪 Testing API..."
sleep 15
for i in {1..5}; do
  if curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    print_status "✅ API is responding"
    break
  else
    print_warning "API not ready yet (attempt $i/5)..."
    sleep 10
  fi
  if [ $i -eq 5 ]; then
    print_warning "API taking longer than expected to start"
  fi
done

print_status "📊 Resource usage:"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"

print_status "🎉 Ollama Docker setup completed successfully!"
print_status "📖 Check logs with: docker-compose logs -f"
print_status "🛑 Stop services with: docker-compose down"