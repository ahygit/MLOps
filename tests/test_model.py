import pytest
import pandas as pd
import numpy as np
import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), '..'))

from model.model import preprocess_data, train_model

def test_preprocess_data():
    """Test data preprocessing function."""
    # Create sample data
    sample_data = pd.DataFrame({
        'Time': [1, 2, 3],
        'V1': [0.1, 0.2, 0.3],
        'V2': [0.4, 0.5, 0.6],
        'Amount': [100, 200, 300],
        'Class': [0, 1, 0]
    })
    
    X, y = preprocess_data(sample_data)
    
    assert X.shape[0] == 3
    assert X.shape[1] == 4  # Features without Class
    assert len(y) == 3
    assert list(y) == [0, 1, 0]

def test_train_model():
    """Test model training function."""
    # Create synthetic data
    np.random.seed(42)
    X = np.random.rand(100, 4)
    y = np.random.randint(0, 2, 100)
    
    model, X_test, y_test = train_model(X, y, test_size=0.3)
    
    assert model is not None
    assert X_test.shape[0] == 30  # 30% of 100
    assert len(y_test) == 30
    assert hasattr(model, 'predict')
