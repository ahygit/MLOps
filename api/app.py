from flask import Flask, request, jsonify, render_template
import mlflow
import pandas as pd
import os
import logging
import time
import joblib
from mlflow.pyfunc import load_model
from flask_basicauth import BasicAuth
from prometheus_client import Counter, Histogram, Gauge, generate_latest, CONTENT_TYPE_LATEST
import psutil

app = Flask(__name__)
app.config['BASIC_AUTH_USERNAME'] = os.environ.get('AUTH_USERNAME', 'admin')
app.config['BASIC_AUTH_PASSWORD'] = os.environ.get('AUTH_PASSWORD', 'MLOPs2025!')

basic_auth = BasicAuth(app)

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

# Prometheus metrics
REQUEST_COUNT = Counter('flask_app_requests_total', 'Total number of requests', ['method', 'endpoint'])
REQUEST_LATENCY = Histogram('flask_app_request_duration_seconds', 'Request latency')
PREDICTION_COUNT = Counter('fraud_predictions_total', 'Total predictions made', ['prediction'])
MODEL_LOAD_TIME = Gauge('model_load_time_seconds', 'Time taken to load the model')
SYSTEM_MEMORY_USAGE = Gauge('system_memory_usage_percent', 'System memory usage percentage')
SYSTEM_CPU_USAGE = Gauge('system_cpu_usage_percent', 'System CPU usage percentage')

# Environment variables and default values
MODEL_URI = os.getenv('MODEL_URI', 'models:/fraud_detection/Production')
SERVER_PORT = os.getenv('PORT', '8000')
DEBUG_MODE = os.getenv('DEBUG', 'False').lower() == 'true'

# Load the model
try:
    start_time = time.time()
    # Try to load from MLflow first, fallback to local file
    try:
        model = load_model(MODEL_URI)
        logging.info(f"Model loaded from MLflow: {MODEL_URI}")
    except:
        # Fallback to local file
        import joblib
        model = joblib.load('model/saved_models/model.pkl')
        logging.info("Model loaded from local file")
    
    load_time = time.time() - start_time
    MODEL_LOAD_TIME.set(load_time)
    logging.info(f"Model loaded successfully in {load_time:.2f} seconds.")
except Exception as e:
    logging.error(f"Error loading model: {e}")
    model = None

@app.route('/')
@basic_auth.required
def index():
    return render_template('index.html')

@app.route('/predict', methods=['POST'])
@basic_auth.required
def predict():
    """Endpoint to make fraud detection predictions."""
    if not model:
        return jsonify({'error': 'Model not loaded'}), 500

    # Try to get JSON data first, then fallback to form data
    try:
        if request.is_json:
            data = request.get_json()
            if 'features' in data:
                # Handle array of features format
                features = data['features'][0] if isinstance(data['features'], list) else data['features']
                # Convert to dictionary with proper field names
                required_fields = ['Time', 'V1', 'V2', 'V3', 'V4', 'V5', 'V6', 'V7', 'V8', 'V9', 'V10',
                                   'V11', 'V12', 'V13', 'V14', 'V15', 'V16', 'V17', 'V18', 'V19', 'V20',
                                   'V21', 'V22', 'V23', 'V24', 'V25', 'V26', 'V27', 'V28', 'Amount']
                if len(features) == len(required_fields):
                    # Ensure all features are numerical
                    data = {}
                    for i, field in enumerate(required_fields):
                        data[field] = float(features[i])
                else:
                    return jsonify({'error': f'Expected {len(required_fields)} features, got {len(features)}'}), 400
        else:
            data = request.form.to_dict()
    except (ValueError, TypeError) as e:
        return jsonify({'error': f'Invalid numerical values in request: {str(e)}'}), 400

    if not data:
        return jsonify({'error': 'No data provided'}), 400

    try:
        # Input validation
        required_fields = ['Time', 'V1', 'V2', 'V3', 'V4', 'V5', 'V6', 'V7', 'V8', 'V9', 'V10',
                           'V11', 'V12', 'V13', 'V14', 'V15', 'V16', 'V17', 'V18', 'V19', 'V20',
                           'V21', 'V22', 'V23', 'V24', 'V25', 'V26', 'V27', 'V28', 'Amount']

        if not all(field in data for field in required_fields):
            missing_fields = [field for field in required_fields if field not in data]
            return jsonify({'error': f'Missing required fields: {missing_fields}'}), 400

        # Convert string values to float for model prediction
        try:
            numerical_data = {}
            for field in required_fields:
                numerical_data[field] = float(data[field])
        except ValueError as e:
            return jsonify({'error': f'Invalid numerical value in input data: {str(e)}'}), 400

        df = pd.DataFrame([numerical_data])
        
        # Record prediction metrics
        start_time = time.time()
        prediction = model.predict(df)[0]  # Probability of class 1 (fraud)
        REQUEST_LATENCY.observe(time.time() - start_time)
        
        logging.info(f"Prediction: {prediction}")
        is_fraud = prediction > 0.5
        
        # Update prediction counter
        PREDICTION_COUNT.labels(prediction='fraud' if is_fraud else 'legitimate').inc()

        # Log prediction and input data for monitoring
        logging.info(f"Input data: {data}")
        logging.info(f"Prediction: {prediction}, Is Fraud: {is_fraud}")

        return jsonify({'prediction': float(prediction), 'is_fraud': bool(is_fraud)})
    except Exception as e:
        logging.error(f"Error during prediction: {e}")
        return jsonify({'error': 'An error occurred during prediction'}), 500

@app.route('/metrics')
def metrics():
    """Prometheus metrics endpoint."""
    # Update system metrics
    SYSTEM_MEMORY_USAGE.set(psutil.virtual_memory().percent)
    SYSTEM_CPU_USAGE.set(psutil.cpu_percent())
    
    return generate_latest(), 200, {'Content-Type': CONTENT_TYPE_LATEST}

@app.route('/health')
def health():
    """Health check endpoint."""
    if model:
        return jsonify({'status': 'healthy', 'model_loaded': True}), 200
    else:
        return jsonify({'status': 'unhealthy', 'model_loaded': False}), 503

@app.before_request
def before_request():
    """Record request metrics."""
    REQUEST_COUNT.labels(method=request.method, endpoint=request.endpoint).inc()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=int(SERVER_PORT), debug=DEBUG_MODE)