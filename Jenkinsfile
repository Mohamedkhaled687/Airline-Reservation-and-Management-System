pipeline {
    agent any

    options {
        timeout(time: 15, unit: 'MINUTES')
        timestamps()
        ansiColor('xterm')
    }

    parameters {
        string(
            name: 'MSYS2_UCRT_BIN',
            defaultValue: 'C:\\msys64\\ucrt64\\bin',
            description: 'Path to MSYS2 UCRT64 bin directory containing g++ and mingw32-make'
        )
        booleanParam(
            name: 'RUN_CLEAN_BUILD',
            defaultValue: true,
            description: 'Whether to clean bin/ and build/ before building'
        )
        booleanParam(
            name: 'ENABLE_AFRP_HOOK',
            defaultValue: false,
            description: 'Whether to trigger external AFRP universal hook on build failure'
        )
        string(
            name: 'AFRP_HOOK_CMD',
            defaultValue: 'python C:/afrp/afrp_hook.py',
            description: 'External command to invoke AFRP universal hook script on failure'
        )
    }

    environment {
        PATH = "${params.MSYS2_UCRT_BIN};${env.PATH}"
        MSYS2_UCRT_BIN = "${params.MSYS2_UCRT_BIN}"
        REPORTS_DIR = "reports"
        LOGS_DIR = "reports\\logs"
        DUMPS_DIR = "reports\\dumps"
    }

    stages {
        stage('Preflight & Environment') {
            steps {
                powershell '''
                    Write-Host "=== AFRP CI Preflight & Environment Check ===" -ForegroundColor Cyan
                    
                    # 1. Toolchain Verification
                    Write-Host "Checking toolchain in PATH..." -ForegroundColor Gray
                    & g++ --version | Select-Object -First 1
                    & mingw32-make --version | Select-Object -First 1

                    # 2. Git Metadata
                    Write-Host "Checking repository status..." -ForegroundColor Gray
                    & git rev-parse HEAD
                    & git status --short

                    # 3. Validate AFRP Manifest
                    if (Test-Path "afrp.config.json") {
                        Write-Host "Validating afrp.config.json..." -ForegroundColor Gray
                        Get-Content "afrp.config.json" -Raw | ConvertFrom-Json | Out-Null
                        Write-Host "afrp.config.json is valid." -ForegroundColor Green
                    } else {
                        Write-Host "WARNING: afrp.config.json not found." -ForegroundColor Yellow
                    }

                    # 4. Prepare Standardized Artifact Directories
                    if (Test-Path "reports") {
                        Remove-Item -Recurse -Force "reports"
                    }
                    New-Item -ItemType Directory -Path "reports\\logs" -Force | Out-Null
                    New-Item -ItemType Directory -Path "reports\\dumps" -Force | Out-Null
                    Write-Host "Standardized artifact directories initialized under reports/" -ForegroundColor Green
                '''
            }
        }

        stage('Build Production Binary') {
            steps {
                powershell '''
                    Write-Host "=== Stage: Build Production Binary ===" -ForegroundColor Cyan
                    
                    if (!(Test-Path "bin")) { New-Item -ItemType Directory -Path "bin" | Out-Null }
                    if ($env:RUN_CLEAN_BUILD -eq "true" -and (Test-Path "build")) {
                        Remove-Item -Recurse -Force "build"
                    }

                    $buildLog = "reports\\logs\\build.log"
                    Write-Host "Compiling AirlineReservationSystem.exe (logging to $buildLog)..." -ForegroundColor Gray

                    $srcs = (Get-ChildItem -Recurse -Filter *.cpp src | ForEach-Object { $_.FullName })
                    
                    # Compile production target and tee output
                    & g++ -std=c++17 -Wall -Wextra -Iinclude -Ithird_party @srcs -o bin/AirlineReservationSystem.exe 2>&1 | Tee-Object -FilePath $buildLog

                    if ($LASTEXITCODE -ne 0) {
                        Write-Host "FATAL: Production build failed with exit code $LASTEXITCODE" -ForegroundColor Red
                        exit $LASTEXITCODE
                    }

                    Write-Host "Production build successful: bin/AirlineReservationSystem.exe" -ForegroundColor Green
                '''
            }
        }

        stage('Tier L0: Unit Tests') {
            steps {
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
                    powershell '''
                        Write-Host "=== Stage: Tier L0 — Fast Isolated Unit Tests ===" -ForegroundColor Cyan
                        $logFile = "reports\\logs\\l0.log"
                        
                        & powershell -ExecutionPolicy Bypass -File .\\run_tests.ps1 -Tier l0 -Xml 2>&1 | Tee-Object -FilePath $logFile
                        if ($LASTEXITCODE -ne 0) {
                            Write-Host "Tier L0 execution failed with exit code $LASTEXITCODE" -ForegroundColor Red
                            exit $LASTEXITCODE
                        }
                    '''
                }
            }
        }

        stage('Tier L1: Integration Tests') {
            steps {
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
                    powershell '''
                        Write-Host "=== Stage: Tier L1 — Service & Integration Tests ===" -ForegroundColor Cyan
                        $logFile = "reports\\logs\\l1.log"
                        
                        & powershell -ExecutionPolicy Bypass -File .\\run_tests.ps1 -Tier l1 -Xml 2>&1 | Tee-Object -FilePath $logFile
                        if ($LASTEXITCODE -ne 0) {
                            Write-Host "Tier L1 execution failed with exit code $LASTEXITCODE" -ForegroundColor Red
                            exit $LASTEXITCODE
                        }
                    '''
                }
            }
        }

        stage('Tier L2: System & UAT Tests') {
            steps {
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
                    powershell '''
                        Write-Host "=== Stage: Tier L2 — End-to-End System UAT Tests ===" -ForegroundColor Cyan
                        $logFile = "reports\\logs\\l2.log"
                        
                        & powershell -ExecutionPolicy Bypass -File .\\run_tests.ps1 -Tier l2 -Xml 2>&1 | Tee-Object -FilePath $logFile
                        if ($LASTEXITCODE -ne 0) {
                            Write-Host "Tier L2 execution failed with exit code $LASTEXITCODE" -ForegroundColor Red
                            exit $LASTEXITCODE
                        }
                    '''
                }
            }
        }

        stage('Verify Test Data Isolation') {
    steps {
        powershell '''
            Write-Host "=== Stage: Verify Production Data Isolation ===" -ForegroundColor Cyan

            # Check for any modified or untracked files in data/, excluding data/Test_Env/*.json
            $violations = & git status --porcelain -- "data/" ":(exclude)data/Test_Env/*.json"
            
            if ($violations) {
                Write-Host "FATAL: Test execution mutated protected files outside data/Test_Env/*.json:" -ForegroundColor Red
                Write-Host $violations -ForegroundColor Red
                exit 1
            }
            Write-Host "Data isolation verified: 0 unauthorized modifications in data/" -ForegroundColor Green
        '''
    }
}

    }

    post {
        always {
            script {
                echo "[AFRP CI] Publishing JUnit test results..."
                junit allowEmptyResults: true, testResults: 'reports/*.xml'

                echo "[AFRP CI] Archiving build and test artifacts..."
                archiveArtifacts artifacts: 'reports/**/*, afrp.config.json', allowEmptyArchive: true
            }
        }

        failure {
            script {
                echo "[AFRP CI STATUS] ================================================================"
                echo "[AFRP CI STATUS] BUILD FAILURE DETECTED."
                echo "[AFRP CI STATUS] Standardized reports and logs are preserved under reports/"
                echo "[AFRP CI STATUS] ================================================================"

                if (params.ENABLE_AFRP_HOOK) {
                    echo "[AFRP HOOK] Triggering external AFRP universal hook..."
                    powershell """
                        & ${params.AFRP_HOOK_CMD} `
                            --job '${env.JOB_NAME}' `
                            --build-number '${env.BUILD_NUMBER}' `
                            --build-url '${env.BUILD_URL}' `
                            --workspace '${env.WORKSPACE}' `
                            --commit '${env.GIT_COMMIT ?: "HEAD"}' `
                            --config 'afrp.config.json'
                    """
                } else {
                    echo "[AFRP HOOK] External AFRP hook is disabled (ENABLE_AFRP_HOOK=false). Skipping agent trigger."
                }
            }
        }

        success {
            script {
                echo "[AFRP CI STATUS] ================================================================"
                echo "[AFRP CI STATUS] BUILD SUCCESSFUL. All test tiers passed deterministically."
                echo "[AFRP CI STATUS] Baseline is 100% green with zero data pollution."
                echo "[AFRP CI STATUS] ================================================================"
            }
        }
    }
}
