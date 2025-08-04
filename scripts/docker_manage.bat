@echo off
REM Docker compose management script for Windows

if "%1"=="up" (
    echo Starting all services...
    docker-compose up -d
    echo Services started. Access points:
    echo - MLflow UI: http://localhost:5000
    echo - API: http://localhost:8000
    echo - Prometheus: http://localhost:9090
    echo - Grafana: http://localhost:3000 (admin/admin)
) else if "%1"=="down" (
    echo Stopping all services...
    docker-compose down
) else if "%1"=="build" (
    echo Building all services...
    docker-compose build
) else if "%1"=="logs" (
    echo Showing logs...
    docker-compose logs -f
) else (
    echo Usage: docker_manage.bat [up^|down^|build^|logs]
    echo   up    - Start all services
    echo   down  - Stop all services  
    echo   build - Build all services
    echo   logs  - Show logs
)
