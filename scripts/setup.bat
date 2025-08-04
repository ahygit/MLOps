@echo off
REM Local setup script for MLOps pipeline (Windows)

echo Setting up MLOps environment...

REM Create virtual environment if it doesn't exist
if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
)

REM Activate virtual environment
echo Activating virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies
echo Installing dependencies...
python -m pip install --upgrade pip
pip install -r requirements.txt
pip install pytest

REM Create necessary directories
echo Creating directories...
if not exist "model\saved_models" mkdir model\saved_models
if not exist "assets" mkdir assets
if not exist "mlruns" mkdir mlruns

echo Setup complete! Virtual environment activated.
echo To run the full pipeline locally, use: scripts\run_local.bat
