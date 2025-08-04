# MLOps Pipeline Quick Setup Script for Windows PowerShell
# This script automates the initial setup and deployment

param(
    [switch]$SkipTests = $false,
    [switch]$Verbose = $false
)

# Set error action preference
$ErrorActionPreference = "Stop"

# Colors for output
$Red = "Red"
$Green = "Green"
$Yellow = "Yellow"
$Blue = "Cyan"

function Write-Status {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor $Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor $Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor $Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor $Red
}

function Test-Command {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Main setup process
try {
    Write-Host "🚀 MLOps Pipeline Quick Setup Started" -ForegroundColor $Green
    Write-Host "======================================" -ForegroundColor $Green
    Write-Host ""

    # Step 1: Prerequisites Check
    Write-Status "Step 1: Checking Prerequisites..."

    # Check Docker
    if (Test-Command "docker") {
        $dockerVersion = docker --version
        Write-Success "Docker found: $dockerVersion"
    } else {
        Write-Error "Docker not found! Please install Docker Desktop first."
        exit 1
    }

    # Check Docker Compose
    if (Test-Command "docker-compose") {
        $composeVersion = docker-compose --version
        Write-Success "Docker Compose found: $composeVersion"
    } else {
        Write-Error "Docker Compose not found! Please install Docker Compose."
        exit 1
    }

    # Check Python
    $pythonCmd = $null
    $pipCmd = $null
    
    if (Test-Command "python") {
        $pythonCmd = "python"
        $pipCmd = "pip"
    } elseif (Test-Command "python3") {
        $pythonCmd = "python3"
        $pipCmd = "pip3"
    } else {
        Write-Error "Python not found! Please install Python 3.9+."
        exit 1
    }
    
    $pythonVersion = & $pythonCmd --version
    Write-Success "Python found: $pythonVersion"

    # Check Git
    if (Test-Command "git") {
        $gitVersion = git --version
        Write-Success "Git found: $gitVersion"
    } else {
        Write-Error "Git not found! Please install Git."
        exit 1
    }

    # Step 2: Environment Setup
    Write-Host ""
    Write-Status "Step 2: Setting up Environment..."

    # Create .env file if not exists
    if (-not (Test-Path ".env")) {
        if (Test-Path ".env.example") {
            Copy-Item ".env.example" ".env"
            Write-Success "Created .env file from template"
        } else {
            Write-Error ".env.example file not found!"
            exit 1
        }
    } else {
        Write-Warning ".env file already exists, skipping creation"
    }

    # Step 3: Python Virtual Environment
    Write-Host ""
    Write-Status "Step 3: Setting up Python Virtual Environment..."

    if (-not (Test-Path "test_env")) {
        & $pythonCmd -m venv test_env
        Write-Success "Created virtual environment: test_env"
    } else {
        Write-Warning "Virtual environment already exists"
    }

    # Activate virtual environment and install dependencies
    Write-Status "Installing Python dependencies..."
    
    # Activate virtual environment
    & ".\test_env\Scripts\Activate.ps1"
    
    if (Test-Path "requirements.txt") {
        & $pipCmd install -r requirements.txt
        Write-Success "Installed Python dependencies"
    } else {
        Write-Error "requirements.txt not found!"
        exit 1
    }

    # Step 4: Docker Setup
    Write-Host ""
    Write-Status "Step 4: Docker Setup and Build..."

    # Check if Docker daemon is running
    try {
        docker ps | Out-Null
    } catch {
        Write-Error "Docker daemon is not running! Please start Docker Desktop."
        exit 1
    }

    # Stop any existing containers
    Write-Status "Stopping existing containers..."
    try {
        docker-compose down 2>$null
    } catch {
        # Ignore errors if no containers are running
    }

    # Build containers
    Write-Status "Building Docker containers (this may take a few minutes)..."
    docker-compose build

    if ($LASTEXITCODE -eq 0) {
        Write-Success "Docker containers built successfully"
    } else {
        Write-Error "Failed to build Docker containers"
        exit 1
    }

    # Step 5: Start Services
    Write-Host ""
    Write-Status "Step 5: Starting Services..."

    docker-compose up -d

    if ($LASTEXITCODE -eq 0) {
        Write-Success "All services started successfully"
    } else {
        Write-Error "Failed to start services"
        exit 1
    }

    # Step 6: Health Checks
    Write-Host ""
    Write-Status "Step 6: Performing Health Checks..."

    # Wait for services to start
    Write-Status "Waiting for services to initialize..."
    Start-Sleep -Seconds 30

    # Function to check service health
    function Test-ServiceHealth {
        param(
            [string]$ServiceName,
            [string]$Url,
            [string]$Auth = $null
        )
        
        Write-Status "Checking $ServiceName..."
        
        try {
            if ($Auth) {
                $headers = @{
                    "Authorization" = "Basic $([Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($Auth)))"
                }
                $response = Invoke-WebRequest -Uri $Url -Headers $headers -UseBasicParsing
            } else {
                $response = Invoke-WebRequest -Uri $Url -UseBasicParsing
            }
            
            if ($response.StatusCode -eq 200) {
                Write-Success "$ServiceName is healthy"
                return $true
            }
        } catch {
            Write-Error "$ServiceName health check failed: $($_.Exception.Message)"
            return $false
        }
        
        return $false
    }

    # Check all services
    $apiHealthy = Test-ServiceHealth "API Service" "http://localhost:8000/health" "admin:MLOPs2025!"
    $mlflowHealthy = Test-ServiceHealth "MLflow" "http://localhost:5000/health"
    $prometheusHealthy = Test-ServiceHealth "Prometheus" "http://localhost:9090/-/healthy"
    $grafanaHealthy = Test-ServiceHealth "Grafana" "http://localhost:3000/api/health"

    # Step 7: Display Service URLs
    Write-Host ""
    Write-Success "🎉 MLOps Pipeline Setup Complete!"
    Write-Host ""
    Write-Host "📊 Service URLs:" -ForegroundColor $Green
    Write-Host "=================="
    Write-Host "🔗 API Service:    http://localhost:8000 (admin/MLOPs2025!)"
    Write-Host "🔗 MLflow UI:      http://localhost:5000"
    Write-Host "🔗 Prometheus:     http://localhost:9090"
    Write-Host "🔗 Grafana:        http://localhost:3000 (admin/MLOPs2025!)"
    Write-Host ""

    # Step 8: Quick Test
    if (-not $SkipTests) {
        Write-Host ""
        Write-Status "Step 8: Running Quick Test..."

        # Test API prediction
        $testJson = @{
            Time = 0
            V1 = -1.359807134
            V2 = -0.072781173
            V3 = 2.536346738
            V4 = 1.378155224
            V5 = -0.33832077
            V6 = 0.462387778
            V7 = 0.239598554
            V8 = 0.098697901
            V9 = 0.363786969
            V10 = 0.090794172
            V11 = -0.551599533
            V12 = -0.617800856
            V13 = -0.991389847
            V14 = -0.311169354
            V15 = 1.468176972
            V16 = -0.470400525
            V17 = 0.207971242
            V18 = 0.025791421
            V19 = 0.403992960
            V20 = 0.251412098
            V21 = -0.018306778
            V22 = 0.277837576
            V23 = -0.110473910
            V24 = 0.066928075
            V25 = 0.128539358
            V26 = -0.189114844
            V27 = 0.133558377
            V28 = -0.021053053
            Amount = 149.62
        } | ConvertTo-Json

        try {
            $headers = @{
                "Authorization" = "Basic $([Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes('admin:MLOPs2025!')))"
                "Content-Type" = "application/json"
            }
            
            $response = Invoke-WebRequest -Uri "http://localhost:8000/predict" -Method POST -Headers $headers -Body $testJson -UseBasicParsing
            
            if ($response.Content -match "prediction") {
                Write-Success "API prediction test passed!"
                Write-Host "Response: $($response.Content)"
            } else {
                Write-Warning "API prediction test failed. Response: $($response.Content)"
            }
        } catch {
            Write-Warning "API prediction test failed: $($_.Exception.Message)"
        }
    }

    # Step 9: Next Steps
    Write-Host ""
    Write-Host "🎯 Next Steps:" -ForegroundColor $Green
    Write-Host "=============="
    Write-Host "1. Open the API web interface: http://localhost:8000"
    Write-Host "2. Check MLflow experiments: http://localhost:5000"
    Write-Host "3. Set up Grafana dashboards: http://localhost:3000"
    Write-Host "4. Run tests: python -m pytest tests/ -v"
    Write-Host "5. Read the full deployment guide: DEPLOYMENT_GUIDE.md"
    Write-Host ""

    Write-Host "📚 Documentation:" -ForegroundColor $Green
    Write-Host "=================="
    Write-Host "- Full deployment guide: DEPLOYMENT_GUIDE.md"
    Write-Host "- API documentation: http://localhost:8000/docs (if available)"
    Write-Host "- Troubleshooting: Check 'docker-compose logs <service>'"
    Write-Host ""

    Write-Host "🐛 Troubleshooting:" -ForegroundColor $Green
    Write-Host "==================="
    Write-Host "- View logs: docker-compose logs"
    Write-Host "- Restart services: docker-compose restart"
    Write-Host "- Stop all: docker-compose down"
    Write-Host "- Rebuild: docker-compose build; docker-compose up -d"
    Write-Host ""

    Write-Success "Setup completed successfully! 🚀"

    # Show virtual environment status
    Write-Host ""
    Write-Status "Virtual environment 'test_env' is now activated."
    Write-Status "To deactivate, run: deactivate"

} catch {
    Write-Error "Setup failed: $($_.Exception.Message)"
    Write-Host ""
    Write-Host "🐛 Troubleshooting Tips:" -ForegroundColor $Yellow
    Write-Host "- Make sure Docker Desktop is running"
    Write-Host "- Check if all prerequisites are installed"
    Write-Host "- Try running with admin privileges"
    Write-Host "- Check the full logs above for specific errors"
    exit 1
}
