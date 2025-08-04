# 🎯 MLOps Pipeline - Complete Step-by-Step Guide

This is your comprehensive guide to reproduce and execute the complete MLOps fraud detection pipeline from scratch.

## 📋 Quick Reference

| Service | URL | Credentials |
|---------|-----|-------------|
| **API Web Interface** | http://localhost:8000 | admin / MLOPs2025! |
| **MLflow Tracking** | http://localhost:5000 | N/A |
| **Prometheus Metrics** | http://localhost:9090 | N/A |
| **Grafana Dashboards** | http://localhost:3000 | admin / MLOPs2025! |

---

## 🚀 Quick Start (5 Minutes)

### Option A: Automated Setup (Recommended)

**For Windows:**
```powershell
# 1. Clone repository
git clone https://github.com/ahygit/MLOps.git
cd MLOps

# 2. Run automated setup
.\quick_setup.ps1

# 3. Validate deployment
python validate_deployment.py
```

**For Linux/Mac:**
```bash
# 1. Clone repository
git clone https://github.com/ahygit/MLOps.git
cd MLOps

# 2. Make executable and run
chmod +x quick_setup.sh
./quick_setup.sh

# 3. Validate deployment
python validate_deployment.py
```

### Option B: Manual Setup

```bash
# 1. Environment setup
cp .env.example .env
python -m venv test_env
test_env\Scripts\activate  # Windows
# source test_env/bin/activate  # Linux/Mac

# 2. Install dependencies
pip install -r requirements.txt

# 3. Start all services
docker-compose up -d

# 4. Wait 30 seconds, then validate
python validate_deployment.py
```

---

## 🧪 Testing Your Deployment

### 1. Quick API Test

**Copy and paste this JSON into PowerShell:**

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

$response = Invoke-WebRequest -Uri "http://localhost:8000/predict" -Method POST -Headers $headers -Body $body
$response.Content
```

**Expected Response:**
```json
{
    "prediction": 0.0,
    "is_fraud": false,
    "confidence": "Legitimate transaction"
}
```

### 2. Web Interface Test

1. Open: http://localhost:8000
2. Login: admin / MLOPs2025!
3. Fill form with sample values (use the values from JSON above)
4. Click "Predict"

### 3. Automated Validation

```bash
python validate_deployment.py
```

Expected output: "All tests passed! Your MLOps pipeline is working correctly."

---

## 🏗️ What This Pipeline Does

### Architecture Components

1. **🤖 ML Model Training**
   - RandomForest classifier for fraud detection
   - Automatic data preprocessing with StandardScaler
   - Model versioning and registration with MLflow

2. **🚀 API Serving**
   - Flask REST API with Basic Authentication
   - Real-time fraud predictions
   - Health monitoring endpoints
   - Prometheus metrics integration

3. **📊 Experiment Tracking**
   - MLflow for model lifecycle management
   - Experiment comparison and model registry
   - Model artifact storage

4. **📈 Monitoring & Observability**
   - Prometheus for metrics collection
   - Grafana for visualization dashboards
   - Real-time system and ML metrics

5. **🔄 CI/CD Pipeline**
   - GitHub Actions for automated testing
   - Docker containerization
   - Automated deployment workflows

### Data Flow

```
Credit Card Transaction Data
    ↓
[Data Preprocessing & Feature Engineering]
    ↓
[Model Training with MLflow Tracking]
    ↓
[Model Registration & Versioning]
    ↓
[Containerized API Deployment]
    ↓
[Real-time Fraud Prediction]
    ↓
[Monitoring & Alerting]
```

---

## 📚 Key Configuration Files

### `.env` - Environment Variables
```bash
# API Authentication
AUTH_USERNAME=admin
AUTH_PASSWORD=MLOPs2025!

# Service Ports
PORT=8000                    # API service
GRAFANA_PORT=3000           # Grafana dashboards
PROMETHEUS_PORT=9090        # Metrics collection
MLFLOW_TRACKING_URI=http://localhost:5000  # Experiment tracking
```

### `docker-compose.yml` - Service Orchestration
- **api**: Flask API server with model serving
- **mlflow**: Experiment tracking and model registry
- **prometheus**: Metrics collection and storage
- **grafana**: Visualization and monitoring dashboards
- **training**: Model training and registration

### `requirements.txt` - Python Dependencies
- **scikit-learn**: Machine learning framework
- **flask**: Web framework for API
- **mlflow**: ML lifecycle management
- **prometheus-client**: Metrics collection
- **pandas, numpy**: Data processing

---

## 🔧 Important Configuration Explanations

### Model Configuration
```python
# model/model.py
MODEL_URI = "models:/fraud_detection/Production"  # MLflow model registry
SCALER_FILE = "model/saved_models/scaler.pkl"     # Feature scaling
```
**Purpose**: Ensures consistent data preprocessing and model versioning.

### API Security
```python
# api/app.py
@auth.verify_password
def verify_password(username, password):
    return username == USERNAME and password == PASSWORD
```
**Purpose**: Protects API endpoints with Basic Authentication.

### Monitoring Setup
```yaml
# monitoring/prometheus.yml
scrape_configs:
  - job_name: 'api'
    static_configs:
      - targets: ['api:8000']
```
**Purpose**: Configures automatic metrics collection from API service.

### Data Preprocessing
```python
# Standardizes all numerical features
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)
```
**Purpose**: Normalizes features for better model performance.

---

## 🐛 Troubleshooting Common Issues

### Issue 1: "Port already in use"
```bash
# Solution: Kill process using port
netstat -ano | findstr :8000  # Windows
kill -9 $(lsof -ti:8000)      # Linux/Mac

# Or change port in .env file
PORT=8001
```

### Issue 2: "Docker containers not starting"
```bash
# Solution: Reset Docker environment
docker-compose down
docker system prune -f
docker-compose up -d
```

### Issue 3: "Model not loading"
```bash
# Solution: Check training logs and retrain
docker-compose logs training
docker-compose restart training
```

### Issue 4: "Authentication failed"
```bash
# Solution: Verify credentials
echo "admin:MLOPs2025!" | base64  # Check encoding
curl -u admin:MLOPs2025! http://localhost:8000/health
```

### Issue 5: "Metrics not collecting"
```bash
# Solution: Wait for metrics to populate (2-3 minutes)
# Check Prometheus targets: http://localhost:9090/targets
curl http://localhost:9090/api/v1/query?query=up
```

---

## 📊 Monitoring Your Pipeline

### Key Metrics to Watch

1. **API Performance**
   - Response time: `prediction_duration_seconds`
   - Request rate: `prediction_requests_total`
   - Error rate: `prediction_errors_total`

2. **Model Performance**
   - Prediction accuracy: Monitor in MLflow
   - Fraud detection rate: Custom metrics
   - Data drift: Compare feature distributions

3. **System Health**
   - CPU/Memory usage: Docker stats
   - Container health: Docker health checks
   - Service availability: Health endpoints

### Grafana Dashboard Setup

1. **Login**: http://localhost:3000 (admin/MLOPs2025!)
2. **Add Datasource**: Prometheus (http://prometheus:9090)
3. **Import Dashboard**: Use ID 1860 for Node Exporter
4. **Create Custom**: Add ML-specific metrics

---

## 🎯 Success Validation Checklist

After setup, verify these work:

- [ ] ✅ All 5 containers running (`docker-compose ps`)
- [ ] ✅ API health check returns "healthy" 
- [ ] ✅ Model prediction works via API
- [ ] ✅ Web form accepts input and returns prediction
- [ ] ✅ MLflow UI shows experiments
- [ ] ✅ Prometheus shows metrics
- [ ] ✅ Grafana login works
- [ ] ✅ All tests pass (`python validate_deployment.py`)

---

## 🚀 Next Steps for Production

### 1. **Security Hardening**
- Use HTTPS with SSL certificates
- Implement JWT tokens instead of Basic Auth
- Add rate limiting and request validation
- Enable audit logging

### 2. **Scalability**
- Deploy to Kubernetes
- Add load balancing
- Implement auto-scaling
- Use managed databases

### 3. **Advanced Monitoring**
- Set up alerting rules
- Add data drift detection
- Implement A/B testing
- Monitor model performance decay

### 4. **ML Operations**
- Automate model retraining
- Implement feature stores
- Add model validation gates
- Enable shadow deployments

---

## 🤝 Support & Resources

### If You Need Help

1. **Check troubleshooting section** above first
2. **Review logs**: `docker-compose logs <service-name>`
3. **Validate environment**: `python validate_deployment.py`
4. **Check documentation**: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)

### Documentation Links

- **MLflow**: https://mlflow.org/docs/
- **Prometheus**: https://prometheus.io/docs/
- **Grafana**: https://grafana.com/docs/
- **Docker Compose**: https://docs.docker.com/compose/

### Best Practices

- **Backup MLflow data** regularly
- **Monitor disk space** for logs and artifacts
- **Update dependencies** for security patches
- **Test deployments** in staging first
- **Document changes** and configurations

---

**🎉 Congratulations! You now have a complete, production-ready MLOps pipeline running locally!**

The pipeline includes model training, serving, monitoring, and CI/CD - everything needed for a real-world ML system.

Ready to deploy to production? Check out the cloud deployment guides in the documentation!
