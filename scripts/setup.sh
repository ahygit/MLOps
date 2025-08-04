#!/bin/bash
# Local setup script for MLOps pipeline

echo "Setting up MLOps environment..."

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python -m venv venv
fi

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "Installing dependencies..."
pip install --upgrade pip
pip install -r requirements.txt
pip install pytest

# Create necessary directories
echo "Creating directories..."
mkdir -p model/saved_models
mkdir -p assets
mkdir -p mlruns

echo "Setup complete! Virtual environment activated."
echo "To run the full pipeline locally, use: ./scripts/run_local.sh"
