# MLOps End-to-End Pipeline Deployment Guide

This guide provides step-by-step instructions to reproduce and execute a complete MLOps pipeline for credit card fraud detection using Docker, MLflow, Prometheus, Grafana, and CI/CD with GitHub Actions.

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Project Overview](#project-overview)
3. [Architecture](#architecture)
4. [Environment Setup](#environment-setup)
5. [Configuration](#configuration)
6. [Deployment Steps](#deployment-steps)
7. [Testing & Validation](#testing--validation)
8. [Monitoring & Observability](#monitoring--observability)
9. [CI/CD Pipeline](#cicd-pipeline)
10. [Troubleshooting](#troubleshooting)

---

## 🛠️ Prerequisites

### Required Software
- **Docker Desktop** (4.0+) with Docker Compose
- **Git** (2.30+)
- **Python** (3.9-3.12) with pip
- **PowerShell** (Windows) or **Bash** (Linux/Mac)
- **VS Code** (recommended IDE)

### System Requirements
- **RAM**: 8GB minimum, 16GB recommended
- **Storage**: 10GB free space
- **CPU**: 4 cores recommended
- **OS**: Windows 10/11, macOS 10.15+, or Ubuntu 18.04+

### Accounts Needed
- **GitHub Account** (for CI/CD)
- **Docker Hub Account** (optional, for image registry)

---

## 🏗️ Project Overview

### What This Pipeline Does
This MLOps pipeline implements a complete fraud detection system that:

1. **Trains** a RandomForest model for credit card fraud detection
2. **Serves** predictions via REST API with authentication
3. **Monitors** model performance and system metrics
4. **Visualizes** metrics through Grafana dashboards
5. **Automates** testing and deployment via GitHub Actions

### Key Technologies
- **MLflow**: Experiment tracking and model registry
- **Docker**: Containerization and orchestration
- **Flask**: REST API serving
- **Prometheus**: Metrics collection
- **Grafana**: Monitoring dashboards
- **GitHub Actions**: CI/CD automation
- **scikit-learn**: Machine learning framework

---

## 🏛️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   GitHub Repo   │    │   Docker Host   │    │   Monitoring    │
│                 │    │                 │    │                 │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │ ┌─────────────┐ │
│ │ Source Code │ │───▶│ │ API Service │ │───▶│ │ Prometheus  │ │
│ │ CI/CD       │ │    │ │ Port: 8000  │ │    │ │ Port: 9090  │ │
│ └─────────────┘ │    │ └─────────────┘ │    │ └─────────────┘ │
│                 │    │                 │    │        │        │
│ ┌─────────────┐ │    │ ┌─────────────┐ │    │        ▼        │
│ │ Model Files │ │    │ │ MLflow      │ │    │ ┌─────────────┐ │
│ │ Tests       │ │    │ │ Port: 5000  │ │    │ │ Grafana     │ │
│ └─────────────┘ │    │ └─────────────┘ │    │ │ Port: 3000  │ │
└─────────────────┘    │                 │    │ └─────────────┘ │
                       │ ┌─────────────┐ │    └─────────────────┘
                       │ │ Training    │ │
                       │ │ Container   │ │
                       │ └─────────────┘ │
                       └─────────────────┘
```

---

## 🔧 Environment Setup

### Step 1: Clone the Repository

```bash
# Clone the repository
git clone https://github.com/ahygit/MLOps.git
cd MLOps

# Verify project structure
ls -la
```

**Expected Output:**
```
├── api/                    # API service files
├── data/                   # Dataset and data scripts
├── docker/                 # Dockerfile configurations
├── model/                  # Model training scripts
├── monitoring/             # Prometheus/Grafana configs
├── scripts/                # Utility scripts
├── tests/                  # Test files
├── .github/workflows/      # CI/CD pipeline
├── docker-compose.yml      # Multi-service orchestration
├── requirements.txt        # Python dependencies
└── .env.example           # Environment template
```

### Step 2: Create Python Virtual Environment

```bash
# Create virtual environment
python -m venv test_env

# Activate environment
# Windows:
test_env\Scripts\activate
# Linux/Mac:
source test_env/bin/activate

# Install dependencies
pip install -r requirements.txt
```

**Purpose**: Isolates Python dependencies and ensures consistent environment across deployments.

### Step 3: Docker Setup Verification

```bash
# Verify Docker installation
docker --version
docker-compose --version

# Check Docker daemon is running
docker ps
```

**Expected Output:**
```
Docker version 24.0.0+
Docker Compose version 2.0.0+
CONTAINER ID   IMAGE   COMMAND   CREATED   STATUS   PORTS   NAMES
```

---

## ⚙️ Configuration

### Step 1: Environment Variables Setup

```bash
# Copy environment template
cp .env.example .env

# Edit .env file with your configurations
# (Use VS Code, notepad, or any text editor)
code .env
```

**Key Configuration Sections:**

#### MLflow Configuration
```bash
MLFLOW_TRACKING_URI=http://localhost:5000        # MLflow UI access
MLFLOW_BACKEND_STORE_URI=sqlite:///mlflow/mlflow.db  # Experiment storage
MLFLOW_DEFAULT_ARTIFACT_ROOT=./mlflow/artifacts      # Model artifacts
```
**Purpose**: Configures experiment tracking and model versioning.

#### API Configuration
```bash
AUTH_USERNAME=admin          # API authentication username
AUTH_PASSWORD=MLOPs2025!     # API authentication password
PORT=8000                    # API service port
DEBUG=False                  # Production mode
```
**Purpose**: Secures API access and defines service endpoints.

#### Monitoring Configuration
```bash
GRAFANA_ADMIN_USER=admin           # Grafana dashboard login
GRAFANA_ADMIN_PASSWORD=MLOPs2025!  # Grafana password
PROMETHEUS_PORT=9090               # Metrics collection port
GRAFANA_PORT=3000                  # Dashboard access port
```
**Purpose**: Enables monitoring and observability of the ML system.

### Step 2: Data Preparation

```bash
# Generate simulated data (if needed)
cd data
python simulate_data.py
cd ..
```

**Purpose**: Creates realistic credit card transaction data for model training and testing.

---

## 🚀 Deployment Steps

### Step 1: Build and Start Services

```bash
# Build all containers
docker-compose build

# Start all services in detached mode
docker-compose up -d

# Verify all services are running
docker-compose ps
```

**Expected Output:**
```
NAME                IMAGE           STATUS          PORTS
mlops-api-1         mlops-api       Up             0.0.0.0:8000->8000/tcp
mlops-grafana-1     grafana/grafana Up             0.0.0.0:3000->3000/tcp
mlops-mlflow-1      mlops-mlflow    Up             0.0.0.0:5000->5000/tcp
mlops-prometheus-1  prom/prometheus Up             0.0.0.0:9090->9090/tcp
mlops-training-1    mlops-training  Up             Exited (0)
```

**Purpose**: 
- **API Service**: Serves ML predictions with authentication
- **MLflow**: Tracks experiments and manages model lifecycle
- **Prometheus**: Collects system and model metrics
- **Grafana**: Provides monitoring dashboards
- **Training**: Trains and registers the ML model

### Step 2: Verify Service Health

```bash
# Check API health
curl -u admin:MLOPs2025! http://localhost:8000/health

# Check MLflow
curl http://localhost:5000/health

# Check Prometheus
curl http://localhost:9090/-/healthy
```

**Expected Responses:**
```json
# API Health
{"model_loaded":true,"status":"healthy"}

# MLflow Health
{"status": "ok"}

# Prometheus Health
Prometheus is Healthy.
```

### Step 3: Model Training Verification

```bash
# Check training logs
docker-compose logs training

# Verify model registration in MLflow
# Open browser: http://localhost:5000
```

**Purpose**: Ensures the fraud detection model is trained and registered successfully.

---

## 🧪 Testing & Validation

### Step 1: API Authentication Test

```bash
# Test authentication
curl -u admin:MLOPs2025! http://localhost:8000/health
```

### Step 2: Model Prediction Test

**Using PowerShell (Windows):**
```powershell
$headers = @{
    "Authorization" = "Basic $([Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes('admin:MLOPs2025!')))"
    "Content-Type" = "application/json"
}

$body = @'
{
    "Time": 0,
    "V1": -1.359807134,
    "V2": -0.072781173,
    "V3": 2.536346738,
    "V4": 1.378155224,
    "V5": -0.33832077,
    "V6": 0.462387778,
    "V7": 0.239598554,
    "V8": 0.098697901,
    "V9": 0.363786969,
    "V10": 0.090794172,
    "V11": -0.551599533,
    "V12": -0.617800856,
    "V13": -0.991389847,
    "V14": -0.311169354,
    "V15": 1.468176972,
    "V16": -0.470400525,
    "V17": 0.207971242,
    "V18": 0.025791421,
    "V19": 0.403992960,
    "V20": 0.251412098,
    "V21": -0.018306778,
    "V22": 0.277837576,
    "V23": -0.110473910,
    "V24": 0.066928075,
    "V25": 0.128539358,
    "V26": -0.189114844,
    "V27": 0.133558377,
    "V28": -0.021053053,
    "Amount": 149.62
}
'@

Invoke-WebRequest -Uri "http://localhost:8000/predict" -Method POST -Headers $headers -Body $body
```

**Expected Response:**
```json
{
    "prediction": 0,
    "is_fraud": false,
    "confidence": "Legitimate transaction"
}
```

### Step 3: Web Interface Test

1. Open browser: `http://localhost:8000`
2. Login with credentials: `admin / MLOPs2025!`
3. Fill form with test values:
   - **Time**: 0
   - **V1-V28**: Use decimal values (e.g., -1.36, 0.24, etc.)
   - **Amount**: 149.62
4. Click "Predict" button

**Purpose**: Validates end-to-end functionality from web form to model prediction.

### Step 4: Automated Testing

```bash
# Run unit tests
python -m pytest tests/ -v

# Run integration tests
python test_api.py
```

**Expected Output:**
```
tests/test_model.py::test_model_training PASSED
tests/test_api.py::test_health_endpoint PASSED
tests/test_api.py::test_prediction_endpoint PASSED
```

---

## 📊 Monitoring & Observability

### Step 1: Access Monitoring Services

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://localhost:3000 | admin / MLOPs2025! |
| **Prometheus** | http://localhost:9090 | N/A |
| **MLflow** | http://localhost:5000 | N/A |
| **API** | http://localhost:8000 | admin / MLOPs2025! |

### Step 2: Grafana Dashboard Setup

1. **Login to Grafana**:
   - URL: http://localhost:3000
   - Username: `admin`
   - Password: `MLOPs2025!`

2. **Verify Datasource**:
   - Go to Configuration → Data Sources
   - Verify Prometheus datasource is connected

3. **Import Dashboard**:
   - Go to Dashboards → Import
   - Use dashboard ID: `1860` (Node Exporter Full)
   - Select Prometheus datasource

4. **Model Metrics Dashboard**:
   - Create custom dashboard for ML metrics
   - Add panels for:
     - Prediction requests per minute
     - Model accuracy over time
     - Response time percentiles
     - Error rates

### Step 3: Key Metrics to Monitor

#### System Metrics
- **CPU Usage**: `rate(cpu_usage_total[5m])`
- **Memory Usage**: `memory_usage_bytes / memory_total_bytes`
- **Disk I/O**: `rate(disk_io_total[5m])`

#### ML Model Metrics
- **Prediction Latency**: `prediction_duration_seconds`
- **Prediction Count**: `prediction_requests_total`
- **Model Accuracy**: `model_accuracy_score`
- **Fraud Detection Rate**: `fraud_predictions_total / total_predictions`

**Purpose**: Provides real-time visibility into system health and model performance.

---

## 🔄 CI/CD Pipeline

### Step 1: GitHub Repository Setup

1. **Fork or Clone Repository**:
   ```bash
   git clone https://github.com/ahygit/MLOps.git
   cd MLOps
   ```

2. **Add Repository Secrets**:
   - Go to GitHub → Settings → Secrets and Variables → Actions
   - Add the following secrets:
     ```
     DOCKER_USERNAME: your_docker_username
     DOCKER_PASSWORD: your_docker_token
     AUTH_PASSWORD: MLOPs2025!
     ```

### Step 2: Pipeline Triggers

The CI/CD pipeline automatically triggers on:

- **Push to main branch**
- **Pull request creation**
- **Manual workflow dispatch**

### Step 3: Pipeline Stages

#### 1. **Test Stage**
```yaml
- name: Run tests
  run: |
    python -m pytest tests/ -v
    python test_api.py
```
**Purpose**: Validates code quality and functionality.

#### 2. **Build Stage**
```yaml
- name: Build Docker images
  run: |
    docker-compose build
```
**Purpose**: Creates containerized artifacts.

#### 3. **Deploy Stage**
```yaml
- name: Deploy to staging
  run: |
    docker-compose up -d
```
**Purpose**: Deploys to staging environment for validation.

### Step 4: Monitor Pipeline

1. Go to GitHub → Actions tab
2. View workflow runs and logs
3. Check deployment status

**Purpose**: Ensures automated quality gates and deployment consistency.

---

## 🔍 Troubleshooting

### Common Issues & Solutions

#### 1. **Port Already in Use**
**Error**: `Port 8000 is already allocated`

**Solution**:
```bash
# Find process using port
netstat -tulpn | grep 8000
# Kill process
kill -9 <PID>
# Or change port in .env file
```

#### 2. **Docker Compose Issues**
**Error**: `Container name conflicts`

**Solution**:
```bash
# Stop all containers
docker-compose down
# Remove containers
docker-compose rm -f
# Restart
docker-compose up -d
```

#### 3. **Model Loading Errors**
**Error**: `Model not found`

**Solution**:
```bash
# Check training logs
docker-compose logs training
# Verify model files
ls -la model/saved_models/
# Retrain model
docker-compose restart training
```

#### 4. **Authentication Issues**
**Error**: `401 Unauthorized`

**Solution**:
```bash
# Verify credentials in .env
cat .env | grep AUTH
# Test authentication
curl -u admin:MLOPs2025! http://localhost:8000/health
```

#### 5. **Memory Issues**
**Error**: `Container killed (OOMKilled)`

**Solution**:
```bash
# Increase Docker memory limit
# Docker Desktop → Settings → Resources → Memory
# Or reduce batch size in training
```

### Log Analysis

```bash
# View all service logs
docker-compose logs

# View specific service logs
docker-compose logs api
docker-compose logs training
docker-compose logs mlflow

# Follow logs in real-time
docker-compose logs -f api
```

### Health Checks

```bash
# Check all service health
curl http://localhost:8000/health
curl http://localhost:5000/health
curl http://localhost:9090/-/healthy
curl http://localhost:3000/api/health
```

---

## 📚 Additional Resources

### Documentation Links
- [MLflow Documentation](https://mlflow.org/docs/latest/index.html)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [Prometheus Configuration](https://prometheus.io/docs/prometheus/latest/configuration/)
- [Grafana Documentation](https://grafana.com/docs/)

### Best Practices
1. **Security**: Use strong passwords and rotate credentials regularly
2. **Monitoring**: Set up alerts for critical metrics
3. **Backup**: Regular backup of MLflow experiments and models
4. **Scaling**: Consider Kubernetes for production deployments
5. **Versioning**: Use semantic versioning for models and code

### Next Steps
1. **Production Deployment**: Deploy to cloud platforms (AWS, GCP, Azure)
2. **Model Monitoring**: Implement data drift detection
3. **A/B Testing**: Add model comparison capabilities
4. **Advanced Monitoring**: Implement custom metrics and alerts
5. **Security Hardening**: Add HTTPS, rate limiting, and audit logging

---

## 🎯 Success Criteria

After completing this guide, you should have:

✅ **Working MLOps Pipeline**:
- [ ] All 5 services running successfully
- [ ] Model trained and registered in MLflow
- [ ] API serving predictions with authentication
- [ ] Monitoring dashboards operational
- [ ] CI/CD pipeline executing

✅ **Validated Functionality**:
- [ ] Health checks passing
- [ ] Prediction API working
- [ ] Web interface functional
- [ ] Tests passing
- [ ] Metrics collecting

✅ **Operational Readiness**:
- [ ] Monitoring alerts configured
- [ ] Documentation complete
- [ ] Troubleshooting procedures tested
- [ ] Backup and recovery plan
- [ ] Security measures implemented

---

## 🤝 Support

If you encounter issues:

1. **Check troubleshooting section** above
2. **Review service logs** using Docker commands
3. **Verify environment configuration** in `.env` file
4. **Check system requirements** and dependencies
5. **Create GitHub issue** with detailed error logs

---

**Congratulations! You now have a complete, production-ready MLOps pipeline for fraud detection! 🎉**
