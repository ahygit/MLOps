# MLOps Pipeline Validation Test Script
# This script validates that all components are working correctly

import requests
import json
import time
import sys
from requests.auth import HTTPBasicAuth

# Configuration
BASE_URL = "http://localhost"
API_PORT = 8000
MLFLOW_PORT = 5000
PROMETHEUS_PORT = 9090
GRAFANA_PORT = 3000

USERNAME = "admin"
PASSWORD = "MLOPs2025!"

def print_status(message, status="INFO"):
    colors = {
        "INFO": "\033[94m",
        "SUCCESS": "\033[92m",
        "WARNING": "\033[93m",
        "ERROR": "\033[91m",
        "END": "\033[0m"
    }
    print(f"{colors.get(status, colors['INFO'])}[{status}]{colors['END']} {message}")

def test_service_health(service_name, url, auth=None, expected_content=None):
    """Test if a service is healthy"""
    print_status(f"Testing {service_name} health...", "INFO")
    
    try:
        if auth:
            response = requests.get(url, auth=auth, timeout=10)
        else:
            response = requests.get(url, timeout=10)
        
        if response.status_code == 200:
            if expected_content and expected_content not in response.text:
                print_status(f"{service_name} returned 200 but unexpected content", "WARNING")
                return False
            print_status(f"{service_name} is healthy ✓", "SUCCESS")
            return True
        else:
            print_status(f"{service_name} returned status code: {response.status_code}", "ERROR")
            return False
    
    except requests.exceptions.RequestException as e:
        print_status(f"{service_name} connection failed: {str(e)}", "ERROR")
        return False

def test_api_prediction():
    """Test API prediction endpoint"""
    print_status("Testing API prediction endpoint...", "INFO")
    
    # Sample fraud detection data
    test_data = {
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
    
    try:
        url = f"{BASE_URL}:{API_PORT}/predict"
        auth = HTTPBasicAuth(USERNAME, PASSWORD)
        headers = {"Content-Type": "application/json"}
        
        response = requests.post(
            url, 
            json=test_data, 
            auth=auth, 
            headers=headers,
            timeout=30
        )
        
        if response.status_code == 200:
            result = response.json()
            if "prediction" in result:
                prediction = result["prediction"]
                is_fraud = result.get("is_fraud", "unknown")
                print_status(f"Prediction successful: {prediction} (fraud: {is_fraud}) ✓", "SUCCESS")
                return True
            else:
                print_status(f"Unexpected response format: {result}", "ERROR")
                return False
        else:
            print_status(f"Prediction failed with status: {response.status_code}", "ERROR")
            print_status(f"Response: {response.text}", "ERROR")
            return False
    
    except requests.exceptions.RequestException as e:
        print_status(f"Prediction request failed: {str(e)}", "ERROR")
        return False

def test_model_loading():
    """Test if model is loaded in the API"""
    print_status("Testing model loading...", "INFO")
    
    try:
        url = f"{BASE_URL}:{API_PORT}/health"
        auth = HTTPBasicAuth(USERNAME, PASSWORD)
        response = requests.get(url, auth=auth, timeout=10)
        
        if response.status_code == 200:
            health_data = response.json()
            if health_data.get("model_loaded") == True:
                print_status("Model is loaded ✓", "SUCCESS")
                return True
            else:
                print_status("Model is not loaded", "ERROR")
                return False
        else:
            print_status(f"Health check failed: {response.status_code}", "ERROR")
            return False
    
    except requests.exceptions.RequestException as e:
        print_status(f"Model loading check failed: {str(e)}", "ERROR")
        return False

def test_metrics_collection():
    """Test if Prometheus is collecting metrics"""
    print_status("Testing metrics collection...", "INFO")
    
    try:
        # First make a prediction to generate metrics
        test_api_prediction()
        time.sleep(2)  # Wait for metrics to be collected
        
        # Check if metrics are available
        url = f"{BASE_URL}:{PROMETHEUS_PORT}/api/v1/query"
        params = {"query": "prediction_requests_total"}
        response = requests.get(url, params=params, timeout=10)
        
        if response.status_code == 200:
            data = response.json()
            if data.get("status") == "success" and data.get("data", {}).get("result"):
                print_status("Metrics are being collected ✓", "SUCCESS")
                return True
            else:
                print_status("No metrics found - may need more time", "WARNING")
                return False
        else:
            print_status(f"Metrics query failed: {response.status_code}", "ERROR")
            return False
    
    except requests.exceptions.RequestException as e:
        print_status(f"Metrics collection test failed: {str(e)}", "ERROR")
        return False

def main():
    """Main test execution"""
    print("🧪 MLOps Pipeline Validation Tests")
    print("===================================")
    print()
    
    # Wait a moment for services to stabilize
    print_status("Waiting for services to stabilize...", "INFO")
    time.sleep(5)
    
    test_results = {}
    
    # Test 1: Service Health Checks
    print("\n1. Service Health Checks")
    print("------------------------")
    
    test_results["api_health"] = test_service_health(
        "API Service", 
        f"{BASE_URL}:{API_PORT}/health",
        auth=HTTPBasicAuth(USERNAME, PASSWORD),
        expected_content="healthy"
    )
    
    test_results["mlflow_health"] = test_service_health(
        "MLflow",
        f"{BASE_URL}:{MLFLOW_PORT}/health"
    )
    
    test_results["prometheus_health"] = test_service_health(
        "Prometheus",
        f"{BASE_URL}:{PROMETHEUS_PORT}/-/healthy",
        expected_content="Prometheus is Healthy"
    )
    
    test_results["grafana_health"] = test_service_health(
        "Grafana",
        f"{BASE_URL}:{GRAFANA_PORT}/api/health"
    )
    
    # Test 2: Model Loading
    print("\n2. Model Loading Test")
    print("--------------------")
    test_results["model_loading"] = test_model_loading()
    
    # Test 3: API Functionality
    print("\n3. API Functionality Test")
    print("-------------------------")
    test_results["api_prediction"] = test_api_prediction()
    
    # Test 4: Metrics Collection
    print("\n4. Metrics Collection Test")
    print("-------------------------")
    test_results["metrics_collection"] = test_metrics_collection()
    
    # Summary
    print("\n" + "="*50)
    print("📊 TEST SUMMARY")
    print("="*50)
    
    passed = sum(test_results.values())
    total = len(test_results)
    
    for test_name, result in test_results.items():
        status = "✓ PASS" if result else "✗ FAIL"
        color = "SUCCESS" if result else "ERROR"
        print_status(f"{test_name.replace('_', ' ').title()}: {status}", color)
    
    print()
    print_status(f"Tests Passed: {passed}/{total}", "SUCCESS" if passed == total else "WARNING")
    
    if passed == total:
        print_status("🎉 All tests passed! Your MLOps pipeline is working correctly.", "SUCCESS")
        return 0
    else:
        print_status(f"⚠️  {total - passed} test(s) failed. Check the logs above for details.", "ERROR")
        return 1

if __name__ == "__main__":
    try:
        exit_code = main()
        sys.exit(exit_code)
    except KeyboardInterrupt:
        print_status("\nTests interrupted by user", "WARNING")
        sys.exit(1)
    except Exception as e:
        print_status(f"Unexpected error: {str(e)}", "ERROR")
        sys.exit(1)
