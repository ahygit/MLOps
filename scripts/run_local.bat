@echo off
REM Local testing script for Windows

echo Starting MLOps pipeline locally...

REM Activate virtual environment
call venv\Scripts\activate.bat

REM Run tests
echo Running tests...
python -m pytest tests/ -v

REM Train model
echo Training model...
set DATA_PATH=data\creditcard.csv
set MODEL_SAVE_PATH=model\saved_models\model.pkl
python model\model.py

REM Start API server
echo Starting API server...
cd api
python app.py

echo Pipeline completed!
