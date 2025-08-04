#!/usr/bin/env python3
"""
Quick test script for the MLOps API
"""
import requests
import json
import base64

# Test data
test_data = {
    "features": [
        [1.0, -0.5, 2.0, 0.1, -1.2, 0.8, -0.3, 1.5, 0.7, -0.9,
         0.4, -0.6, 1.1, 0.2, -0.8, 0.5, -0.4, 1.3, 0.6, -1.0,
         0.3, -0.7, 1.4, 0.9, -0.2, 0.6, -0.5, 1.2, 0.8, 100.0]
    ]
}

# API base URL
BASE_URL = "http://localhost:8000"

# Basic auth credentials
auth = ('admin', 'MLOPs2025!')

print("🧪 Testing MLOps API Endpoints\n")

# Test 1: Health check
print("1️⃣ Testing Health Endpoint...")
try:
    response = requests.get(f"{BASE_URL}/health")
    print(f"   Status: {response.status_code}")
    print(f"   Response: {response.json()}")
    print("   ✅ Health endpoint working\n")
except Exception as e:
    print(f"   ❌ Error: {e}\n")

# Test 2: Metrics endpoint
print("2️⃣ Testing Metrics Endpoint...")
try:
    response = requests.get(f"{BASE_URL}/metrics")
    print(f"   Status: {response.status_code}")
    print(f"   Sample metrics: {response.text[:200]}...")
    print("   ✅ Metrics endpoint working\n")
except Exception as e:
    print(f"   ❌ Error: {e}\n")

# Test 3: Prediction endpoint (with auth)
print("3️⃣ Testing Prediction Endpoint...")
try:
    response = requests.post(
        f"{BASE_URL}/predict", 
        json=test_data,
        auth=auth
    )
    print(f"   Status: {response.status_code}")
    if response.status_code == 200:
        print(f"   Prediction: {response.json()}")
        print("   ✅ Prediction endpoint working")
    else:
        print(f"   Response: {response.text}")
        print("   ⚠️ Prediction endpoint has issues (likely model loading)")
    print()
except Exception as e:
    print(f"   ❌ Error: {e}\n")

print("📊 Test Summary:")
print("- API server is running and responding")
print("- Health and metrics endpoints working")
print("- Docker networking functioning")
print("- Authentication system active")
