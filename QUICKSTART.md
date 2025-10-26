# AI Docker App - Quick Start Guide

## 🚀 One-Command Setup

Run this single command to install Docker and start the application:

```bash
cd "/home/mi/Docker Compose Class Task/ai-docker-app" && ./setup.sh
```

## 📋 Manual Setup (if needed)

### 1. Install Docker
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install -y docker.io docker-compose
sudo systemctl start docker
sudo usermod -aG docker $USER
```

### 2. Build and Run
```bash
cd "/home/mi/Docker Compose Class Task/ai-docker-app"
docker-compose build
docker-compose up -d
```

### 3. Access Application
- **Frontend**: http://localhost:3000
- **Backend**: http://localhost:5000/api/message

## 🛠️ Available Commands

```bash
# Using npm scripts (from project root)
npm run build          # Build containers
npm run start          # Start application
npm run start:detached # Start in background
npm run stop           # Stop application
npm run logs           # View logs
npm run status         # Check status
npm run clean          # Clean everything

# Using docker-compose directly
docker-compose build   # Build containers
docker-compose up      # Start application
docker-compose up -d   # Start in background
docker-compose down    # Stop application
docker-compose logs -f # Follow logs
docker-compose ps      # Check status
```

## 🔧 Troubleshooting

### Port Already in Use
```bash
sudo lsof -ti:3000 | xargs kill -9
sudo lsof -ti:5000 | xargs kill -9
```

### Permission Denied
```bash
sudo usermod -aG docker $USER
# Log out and log back in
```

### Clean Restart
```bash
docker-compose down -v --rmi all
docker-compose up --build
```

## 📊 Application Status

Check if everything is working:

```bash
# Test backend
curl http://localhost:5000/api/message

# Test frontend
curl http://localhost:3000

# Check containers
docker-compose ps
```

## 🎯 What You'll See

1. **Frontend** (http://localhost:3000): Beautiful React app with gradient design
2. **Backend API** (http://localhost:5000/api/message): Returns "Hello from Backend"
3. **Health Check** (http://localhost:5000/health): Shows server status

The frontend automatically fetches and displays the message from the backend API!
