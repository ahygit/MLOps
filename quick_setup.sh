#!/bin/bash

# MLOps Pipeline Quick Setup Script
# This script automates the initial setup and deployment

set -e  # Exit on any error

echo "🚀 MLOps Pipeline Quick Setup Started"
echo "======================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Step 1: Prerequisites Check
echo ""
print_status "Step 1: Checking Prerequisites..."

# Check Docker
if command_exists docker; then
    DOCKER_VERSION=$(docker --version)
    print_success "Docker found: $DOCKER_VERSION"
else
    print_error "Docker not found! Please install Docker Desktop first."
    exit 1
fi

# Check Docker Compose
if command_exists docker-compose; then
    COMPOSE_VERSION=$(docker-compose --version)
    print_success "Docker Compose found: $COMPOSE_VERSION"
else
    print_error "Docker Compose not found! Please install Docker Compose."
    exit 1
fi

# Check Python
if command_exists python || command_exists python3; then
    if command_exists python3; then
        PYTHON_CMD="python3"
        PIP_CMD="pip3"
    else
        PYTHON_CMD="python"
        PIP_CMD="pip"
    fi
    PYTHON_VERSION=$($PYTHON_CMD --version)
    print_success "Python found: $PYTHON_VERSION"
else
    print_error "Python not found! Please install Python 3.9+."
    exit 1
fi

# Check Git
if command_exists git; then
    GIT_VERSION=$(git --version)
    print_success "Git found: $GIT_VERSION"
else
    print_error "Git not found! Please install Git."
    exit 1
fi

# Step 2: Environment Setup
echo ""
print_status "Step 2: Setting up Environment..."

# Create .env file if not exists
if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        cp .env.example .env
        print_success "Created .env file from template"
    else
        print_error ".env.example file not found!"
        exit 1
    fi
else
    print_warning ".env file already exists, skipping creation"
fi

# Step 3: Python Virtual Environment
echo ""
print_status "Step 3: Setting up Python Virtual Environment..."

if [ ! -d "test_env" ]; then
    $PYTHON_CMD -m venv test_env
    print_success "Created virtual environment: test_env"
else
    print_warning "Virtual environment already exists"
fi

# Activate virtual environment and install dependencies
print_status "Installing Python dependencies..."
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    # Windows
    source test_env/Scripts/activate
else
    # Linux/Mac
    source test_env/bin/activate
fi

if [ -f "requirements.txt" ]; then
    $PIP_CMD install -r requirements.txt
    print_success "Installed Python dependencies"
else
    print_error "requirements.txt not found!"
    exit 1
fi

# Step 4: Docker Setup
echo ""
print_status "Step 4: Docker Setup and Build..."

# Check if Docker daemon is running
if ! docker ps >/dev/null 2>&1; then
    print_error "Docker daemon is not running! Please start Docker Desktop."
    exit 1
fi

# Stop any existing containers
print_status "Stopping existing containers..."
docker-compose down 2>/dev/null || true

# Build containers
print_status "Building Docker containers (this may take a few minutes)..."
docker-compose build

if [ $? -eq 0 ]; then
    print_success "Docker containers built successfully"
else
    print_error "Failed to build Docker containers"
    exit 1
fi

# Step 5: Start Services
echo ""
print_status "Step 5: Starting Services..."

docker-compose up -d

if [ $? -eq 0 ]; then
    print_success "All services started successfully"
else
    print_error "Failed to start services"
    exit 1
fi

# Step 6: Health Checks
echo ""
print_status "Step 6: Performing Health Checks..."

# Wait for services to start
print_status "Waiting for services to initialize..."
sleep 30

# Function to check service health
check_service() {
    local service_name=$1
    local url=$2
    local auth=$3
    
    print_status "Checking $service_name..."
    
    if [ -n "$auth" ]; then
        response=$(curl -s -w "%{http_code}" -u "$auth" "$url" -o /dev/null)
    else
        response=$(curl -s -w "%{http_code}" "$url" -o /dev/null)
    fi
    
    if [ "$response" = "200" ]; then
        print_success "$service_name is healthy"
        return 0
    else
        print_error "$service_name health check failed (HTTP $response)"
        return 1
    fi
}

# Check all services
check_service "API Service" "http://localhost:8000/health" "admin:MLOPs2025!"
check_service "MLflow" "http://localhost:5000/health" ""
check_service "Prometheus" "http://localhost:9090/-/healthy" ""
check_service "Grafana" "http://localhost:3000/api/health" ""

# Step 7: Display Service URLs
echo ""
print_success "🎉 MLOps Pipeline Setup Complete!"
echo ""
echo "📊 Service URLs:"
echo "=================="
echo "🔗 API Service:    http://localhost:8000 (admin/MLOPs2025!)"
echo "🔗 MLflow UI:      http://localhost:5000"
echo "🔗 Prometheus:     http://localhost:9090"
echo "🔗 Grafana:        http://localhost:3000 (admin/MLOPs2025!)"
echo ""

# Step 8: Quick Test
echo ""
print_status "Step 8: Running Quick Test..."

# Test API prediction
test_json='{"Time":0,"V1":-1.359807134,"V2":-0.072781173,"V3":2.536346738,"V4":1.378155224,"V5":-0.33832077,"V6":0.462387778,"V7":0.239598554,"V8":0.098697901,"V9":0.363786969,"V10":0.090794172,"V11":-0.551599533,"V12":-0.617800856,"V13":-0.991389847,"V14":-0.311169354,"V15":1.468176972,"V16":-0.470400525,"V17":0.207971242,"V18":0.025791421,"V19":0.403992960,"V20":0.251412098,"V21":-0.018306778,"V22":0.277837576,"V23":-0.110473910,"V24":0.066928075,"V25":0.128539358,"V26":-0.189114844,"V27":0.133558377,"V28":-0.021053053,"Amount":149.62}'

prediction_response=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -H "Authorization: Basic $(echo -n 'admin:MLOPs2025!' | base64)" \
    -d "$test_json" \
    http://localhost:8000/predict)

if echo "$prediction_response" | grep -q "prediction"; then
    print_success "API prediction test passed!"
    echo "Response: $prediction_response"
else
    print_warning "API prediction test failed. Response: $prediction_response"
fi

# Step 9: Next Steps
echo ""
echo "🎯 Next Steps:"
echo "=============="
echo "1. Open the API web interface: http://localhost:8000"
echo "2. Check MLflow experiments: http://localhost:5000"
echo "3. Set up Grafana dashboards: http://localhost:3000"
echo "4. Run tests: python -m pytest tests/ -v"
echo "5. Read the full deployment guide: DEPLOYMENT_GUIDE.md"
echo ""

echo "📚 Documentation:"
echo "=================="
echo "- Full deployment guide: DEPLOYMENT_GUIDE.md"
echo "- API documentation: http://localhost:8000/docs (if available)"
echo "- Troubleshooting: Check 'docker-compose logs <service>'"
echo ""

echo "🐛 Troubleshooting:"
echo "==================="
echo "- View logs: docker-compose logs"
echo "- Restart services: docker-compose restart"
echo "- Stop all: docker-compose down"
echo "- Rebuild: docker-compose build && docker-compose up -d"
echo ""

print_success "Setup completed successfully! 🚀"

# Keep virtual environment activated
echo ""
print_status "Virtual environment 'test_env' is now activated."
print_status "To deactivate, run: deactivate"
