#!/bin/bash

# 🚀 AI Docker App - Installation and Setup Script
# This script will install Docker and run the full-stack application

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${PURPLE}================================${NC}"
    echo -e "${PURPLE}$1${NC}"
    echo -e "${PURPLE}================================${NC}"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        print_error "This script should not be run as root"
        exit 1
    fi
}

# Check if Docker is installed
check_docker() {
    if command -v docker &> /dev/null; then
        print_success "Docker is already installed"
        docker --version
        return 0
    else
        print_warning "Docker is not installed"
        return 1
    fi
}

# Check if Docker Compose is installed
check_docker_compose() {
    if command -v docker-compose &> /dev/null; then
        print_success "Docker Compose is already installed"
        docker-compose --version
        return 0
    else
        print_warning "Docker Compose is not installed"
        return 1
    fi
}

# Install Docker on Ubuntu/Debian
install_docker_ubuntu() {
    print_status "Installing Docker on Ubuntu/Debian..."
    
    # Update package index
    sudo apt update
    
    # Install required packages
    sudo apt install -y apt-transport-https ca-certificates curl gnupg lsb-release
    
    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Set up the stable repository
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Update package index again
    sudo apt update
    
    # Install Docker Engine
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    
    # Start and enable Docker service
    sudo systemctl start docker
    sudo systemctl enable docker
    
    # Add user to docker group
    sudo usermod -aG docker $USER
    
    print_success "Docker installed successfully!"
    print_warning "Please log out and log back in for group changes to take effect"
}

# Install Docker Compose
install_docker_compose() {
    print_status "Installing Docker Compose..."
    
    # Get latest version
    DOCKER_COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep 'tag_name' | cut -d\" -f4)
    
    # Download and install
    sudo curl -L "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    
    # Make executable
    sudo chmod +x /usr/local/bin/docker-compose
    
    # Create symlink
    sudo ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose
    
    print_success "Docker Compose installed successfully!"
}

# Detect OS and install Docker
install_docker() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            OS=$NAME
            VER=$VERSION_ID
        fi
        
        case $OS in
            "Ubuntu"|"Debian GNU/Linux")
                install_docker_ubuntu
                ;;
            *)
                print_error "Unsupported Linux distribution: $OS"
                print_status "Please install Docker manually from: https://docs.docker.com/get-docker/"
                exit 1
                ;;
        esac
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        print_error "macOS detected. Please install Docker Desktop from: https://www.docker.com/products/docker-desktop"
        exit 1
    else
        print_error "Unsupported operating system: $OSTYPE"
        exit 1
    fi
}

# Build and run the application
run_application() {
    print_header "Building and Running AI Docker App"
    
    # Navigate to project directory
    cd "/home/mi/Docker Compose Class Task/ai-docker-app"
    
    # Check if project files exist
    if [ ! -f "docker-compose.yml" ]; then
        print_error "docker-compose.yml not found. Please ensure you're in the correct directory."
        exit 1
    fi
    
    print_status "Building Docker containers..."
    docker-compose build
    
    print_status "Starting application..."
    docker-compose up -d
    
    print_success "Application started successfully!"
    
    # Wait a moment for services to start
    sleep 5
    
    # Check if services are running
    print_status "Checking service status..."
    docker-compose ps
    
    print_header "Application Access Points"
    echo -e "${CYAN}Frontend:${NC} http://localhost:3000"
    echo -e "${CYAN}Backend API:${NC} http://localhost:5000/api/message"
    echo -e "${CYAN}Health Check:${NC} http://localhost:5000/health"
    
    print_header "Useful Commands"
    echo -e "${YELLOW}View logs:${NC} docker-compose logs -f"
    echo -e "${YELLOW}Stop app:${NC} docker-compose down"
    echo -e "${YELLOW}Restart:${NC} docker-compose restart"
    echo -e "${YELLOW}Status:${NC} docker-compose ps"
}

# Test the application
test_application() {
    print_header "Testing Application"
    
    # Test backend health endpoint
    print_status "Testing backend health endpoint..."
    if curl -s http://localhost:5000/health > /dev/null; then
        print_success "Backend health check passed"
    else
        print_error "Backend health check failed"
    fi
    
    # Test backend API endpoint
    print_status "Testing backend API endpoint..."
    if curl -s http://localhost:5000/api/message > /dev/null; then
        print_success "Backend API endpoint working"
    else
        print_error "Backend API endpoint failed"
    fi
    
    # Test frontend
    print_status "Testing frontend..."
    if curl -s http://localhost:3000 > /dev/null; then
        print_success "Frontend is accessible"
    else
        print_error "Frontend is not accessible"
    fi
}

# Main execution
main() {
    print_header "AI Docker App - Installation Script"
    
    check_root
    
    # Check and install Docker if needed
    if ! check_docker; then
        print_status "Installing Docker..."
        install_docker
    fi
    
    # Check and install Docker Compose if needed
    if ! check_docker_compose; then
        print_status "Installing Docker Compose..."
        install_docker_compose
    fi
    
    # Run the application
    run_application
    
    # Test the application
    test_application
    
    print_header "Installation Complete!"
    print_success "Your AI Docker App is now running!"
    print_status "Open http://localhost:3000 in your browser to see the application"
}

# Run main function
main "$@"
