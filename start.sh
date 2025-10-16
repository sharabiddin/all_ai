#!/bin/bash

echo "🚀 Starting Ollama with Docker..."
echo "📊 System specs: 4GB RAM, 100GB storage"
echo "🔧 Optimized for low memory usage"

# Create models directory if it doesn't exist
mkdir -p ./models

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Check available memory
AVAILABLE_MEMORY=$(free -m | awk 'NR==2{printf "%.0f", $7}' 2>/dev/null || echo "Unknown")
echo "💾 Available memory: ${AVAILABLE_MEMORY}MB"

# Start services
echo "🔄 Starting Ollama and WebUI..."
docker-compose up -d

# Wait for services to be ready
echo "⏳ Waiting for services to start..."
sleep 10

# Check if services are running
if docker-compose ps | grep -q "Up"; then
    echo "✅ Services started successfully!"
    echo ""
    echo "🌐 Ollama API: http://localhost:11434"
    echo "🖥️  Web UI: http://localhost:8080"
    echo ""
    echo "📖 To download a model (recommended for 4GB RAM):"
    echo "   docker exec ollama ollama pull llama3.2:1b"
    echo "   docker exec ollama ollama pull phi3:mini"
    echo ""
    echo "📊 To monitor resources:"
    echo "   docker stats"
    echo ""
    echo "🛑 To stop:"
    echo "   docker-compose down"
else
    echo "❌ Failed to start services. Check logs:"
    echo "   docker-compose logs"
fi