# Ollama Docker Setup (4GB RAM Optimized)

A Docker-based Ollama setup optimized for servers with 4GB RAM and 100GB storage. Includes automatic model downloading and memory optimization.

## 🚀 Server Deployment

### Prerequisites
- Ubuntu/Debian server with 4GB+ RAM
- Docker and Docker Compose
- Git

### IPv6/IPv4 Server Deployment (Automated)

**🚀 One-Command Deployment (Recommended)**
```bash
# SSH to your server
ssh user@[your-ipv6-address]  # or ssh user@your-ipv4-address

# Deploy automatically from GitHub
curl -fsSL https://raw.githubusercontent.com/sharabiddin/all_ai/main/deployment-command.sh | bash
```

**📋 Manual Deployment (Alternative)**
```bash
# SSH to your server
ssh user@[your-ipv6-address]

# Download, review, and execute
curl -O https://raw.githubusercontent.com/sharabiddin/all_ai/main/deployment-command.sh
chmod +x deployment-command.sh
./deployment-command.sh
```

### 🌐 Access Your Deployment

After deployment completes, access your Ollama setup:
- **IPv4**: http://your-server-ip:11434 and http://your-server-ip:8080
- **IPv6**: http://[your-ipv6-address]:11434 and http://[your-ipv6-address]:8080

### 🤖 GitHub Actions Workflow

The repository includes automated workflows that:
- ✅ Validate Docker Compose configuration
- ✅ Test deployment script syntax
- ✅ Generate deployment instructions
- ✅ Create ready-to-use deployment commands

> **📝 Note**: Due to IPv6 limitations in GitHub Actions, the workflow creates deployment scripts that you run on your server, rather than trying to deploy directly.

## 💻 Local Development

1. **Start the services:**
   ```bash
   ./start.sh
   ```

2. **Access locally:**
   - Ollama API: http://localhost:11434
   - Web UI: http://localhost:8080

## 🤖 Pre-installed Models

The setup automatically downloads optimized models:
- **qwen2.5:0.5b** (397MB) - Ultra-lightweight, fastest inference
- **qwen2.5:1.5b** (1.0GB) - Auto-downloaded after health check

## 📦 Additional Recommended Models

Small, efficient models for 4GB RAM servers:

```bash
# Pull additional lightweight models
docker exec ollama ollama pull llama3.2:1b     # 1.3GB
docker exec ollama ollama pull phi3:mini       # 2.3GB
docker exec ollama ollama pull gemma2:2b       # 1.6GB
```

## 🔌 API Usage

### cURL Examples

```bash
# For IPv4
curl -X GET http://your-server-ip:11434/api/tags

# For IPv6 (note the brackets)
curl -X GET http://[your-ipv6-address]:11434/api/tags

# Generate text (IPv6 example)
curl -X POST http://[your-ipv6-address]:11434/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen2.5:0.5b",
    "prompt": "What is artificial intelligence?",
    "stream": false
  }'

# Chat conversation (IPv6 example)
curl -X POST http://[your-ipv6-address]:11434/api/chat \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen2.5:0.5b",
    "messages": [
      {
        "role": "user",
        "content": "Hello! How are you?"
      }
    ],
    "stream": false
  }'
```

## Manual Commands

```bash
# Start services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Monitor resource usage
docker stats

# List available models
docker exec ollama ollama list

# Remove a model
docker exec ollama ollama rm model-name
```

## Memory Optimization Features

- **Limited to 1 loaded model** at a time
- **Single parallel request** processing
- **Queue limit of 4** requests
- **Flash attention** enabled
- **Quantized KV cache** (q4_0)
- **3GB memory limit** for Ollama container
- **512MB limit** for WebUI

## Storage Management

Models are stored in `./models` directory. Monitor disk usage:

```bash
# Check disk usage
df -h ./models

# Clean up unused models
docker exec ollama ollama rm unused-model
```

## Troubleshooting

1. **Out of memory errors:**
   - Use smaller models (1B-2B parameters)
   - Ensure only one model is loaded
   - Restart services: `docker-compose restart`

2. **Slow responses:**
   - Normal for CPU-only inference
   - Consider upgrading to GPU-enabled server

3. **Service won't start:**
   - Check Docker is running
   - View logs: `docker-compose logs`
   - Check available disk space

## ⚙️ Configuration

### Environment Setup

1. **Copy environment template:**
   ```bash
   cp .env.template .env
   ```

2. **Edit `.env` file for your server:**
   ```bash
   nano .env
   ```

### Key Configuration Options
- **Memory limits** - Adjust based on server RAM
- **Port numbers** - Change if needed for security
- **Model storage location** - Configure storage path
- **Performance tuning** - Optimize for your hardware

## 🔒 Security Considerations

- Change `WEBUI_SECRET_KEY` in production
- Use firewall to restrict access to ports 8080/11434
- Consider using reverse proxy with SSL
- Regular security updates of Docker images

## 📊 Monitoring

```bash
# Monitor resource usage
docker stats

# View logs
docker-compose logs -f

# Check service health
docker ps
```

## 🔄 Updates

```bash
# Pull latest changes
git pull origin main

# Update and restart services
./deploy.sh
```