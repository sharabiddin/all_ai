#!/bin/bash

# Check if running from GitHub
FROM_GITHUB=false
if [[ "$1" == "--from-github" ]]; then
    FROM_GITHUB=true
    echo "🌐 Deploying directly from GitHub..."
else
    echo "🚀 Deploying Ollama Docker Setup..."
fi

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

# Check if running as root or with sudo
if [[ $EUID -eq 0 ]]; then
    print_warning "Running as root user"
else
    print_status "Running as non-root user (recommended)"
fi

# Clone repository if running from GitHub
if [[ "$FROM_GITHUB" == true ]]; then
    print_status "Cloning repository from GitHub..."
    if [ ! -d "/opt/ollama-docker" ]; then
        sudo mkdir -p /opt/ollama-docker
        sudo chown -R $USER:$USER /opt/ollama-docker
        git clone https://github.com/sharabiddin/all_ai.git /opt/ollama-docker
        cd /opt/ollama-docker
    else
        cd /opt/ollama-docker
        git pull origin main
    fi
fi

# Update system packages
print_status "Updating system packages..."
sudo apt update

# Install Docker if not installed
if ! command -v docker &> /dev/null; then
    print_status "Installing Docker..."
    sudo apt install -y docker.io
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
    print_warning "Please log out and log back in to apply Docker group changes"
else
    print_status "Docker is already installed"
fi

# Install Docker Compose if not installed
if ! command -v docker-compose &> /dev/null; then
    print_status "Installing Docker Compose..."
    sudo apt install -y docker-compose
else
    print_status "Docker Compose is already installed"
fi

# Create models directory
print_status "Creating models directory..."
mkdir -p ./models

# Set up environment file
print_status "Setting up environment configuration..."
if [[ ! -f .env ]]; then
    cp .env .env.backup 2>/dev/null || true
    print_status "Environment file ready"
else
    print_status "Environment file already exists"
fi

# Check system resources
print_status "Checking system resources..."
TOTAL_MEM=$(free -m | awk 'NR==2{printf "%.0f", $2}')
AVAILABLE_MEM=$(free -m | awk 'NR==2{printf "%.0f", $7}')
DISK_SPACE=$(df -h . | awk 'NR==2 {print $4}')

echo "💾 Total Memory: ${TOTAL_MEM}MB"
echo "💾 Available Memory: ${AVAILABLE_MEM}MB"
echo "💿 Available Disk Space: ${DISK_SPACE}"

if [[ $TOTAL_MEM -lt 3000 ]]; then
    print_warning "Low memory detected (${TOTAL_MEM}MB). Performance may be limited."
fi

# Stop existing services
print_status "Stopping existing services..."
docker-compose down 2>/dev/null || true

# Pull latest images
print_status "Pulling latest Docker images..."
docker-compose pull

# Start services
print_status "Starting Ollama services..."
docker-compose up -d

# Wait for services to be ready
print_status "Waiting for services to start..."
sleep 15

# Check service status
print_status "Checking service status..."
if docker ps | grep -q "ollama"; then
    print_status "✅ Ollama API is running"
    echo "🌐 Ollama API: http://localhost:11434"
else
    print_error "❌ Ollama API failed to start"
fi

if docker ps | grep -q "ollama-webui"; then
    print_status "✅ Web UI is running"
    echo "🖥️  Web UI: http://localhost:8080"
else
    print_error "❌ Web UI failed to start"
fi

# Check model downloader
if docker ps -a | grep -q "model-downloader"; then
    DOWNLOADER_STATUS=$(docker ps -a --filter name=model-downloader --format "table {{.Status}}")
    print_status "Model downloader status: $DOWNLOADER_STATUS"
fi

# Show resource usage
print_status "Current resource usage:"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"

print_status "🎉 Deployment completed!"
print_status "📖 Check logs with: docker-compose logs -f"
print_status "🛑 Stop services with: docker-compose down"

echo ""
print_status "🔗 Access Points:"
echo "   • Ollama API: http://$(hostname -I | awk '{print $1}'):11434"
echo "   • Web UI: http://$(hostname -I | awk '{print $1}'):8080"
echo ""
print_status "📊 Monitor with: docker stats"