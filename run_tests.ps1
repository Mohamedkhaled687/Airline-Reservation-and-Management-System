# ==============================================================================
# Automated Test Runner for Airline Reservation and Management System
# Supports MSYS2 UCRT toolchain, 3 test tiers (L0, L1, L2), and JUnit XML reports.
# Standardized for Jenkins CI/CD and AFRP trigger-based debugging architecture.
# ==============================================================================

param (
    [ValidateSet("all", "l0", "l1", "l2")]
    [string]$Tier = "all",
    [switch]$Xml,
    [switch]$Rebuild,
    [string]$ReportDir = "reports"
)

$ErrorActionPreference = "Stop"

# Configurable MSYS2 UCRT toolchain path (Jenkins parameter / env var compatible)
$ucrtBin = if ($env:MSYS2_UCRT_BIN) { $env:MSYS2_UCRT_BIN } else { "C:\msys64\ucrt64\bin" }
if ($env:Path -notlike "*$ucrtBin*") {
    $env:Path = "$ucrtBin;" + $env:Path
}

# Ensure standardized output directories exist
if (!(Test-Path "bin")) { New-Item -ItemType Directory -Path "bin" | Out-Null }
if ($Xml) {
    if (!(Test-Path $ReportDir)) { New-Item -ItemType Directory -Path $ReportDir | Out-Null }
    $logsDir = Join-Path $ReportDir "logs"
    $dumpsDir = Join-Path $ReportDir "dumps"
    if (!(Test-Path $logsDir)) { New-Item -ItemType Directory -Path $logsDir | Out-Null }
    if (!(Test-Path $dumpsDir)) { New-Item -ItemType Directory -Path $dumpsDir | Out-Null }
}

Write-Host "================================================================" -ForegroundColor Cyan
Write-Host " Airline Reservation System Test Runner: Tier [$Tier]" -ForegroundColor Cyan
Write-Host " Toolchain: $ucrtBin" -ForegroundColor Gray
Write-Host "================================================================" -ForegroundColor Cyan

$nonMainSrcs = (Get-ChildItem -Recurse -Filter *.cpp src | Where-Object { $_.Name -ne "main.cpp" -and $_.Name -ne "Menu.cpp" } | ForEach-Object { $_.FullName })

function Run-Suite {
    param (
        [string]$Name,
        [string]$Source,
        [string[]]$ExtraSrcs,
        [string]$ExeName
    )

    $exePath = "bin\$ExeName.exe"
    $needsCompile = $Rebuild -or !(Test-Path $exePath) -or ((Get-Item $Source).LastWriteTime -gt (Get-Item $exePath).LastWriteTime)

    if ($needsCompile) {
        Write-Host "  [Compiling] $ExeName..." -ForegroundColor Gray
        $cmdArgs = @("-std=c++17", "-Wall", "-Wextra", "-Iinclude", "-Ithird_party", $Source) + $ExtraSrcs + @("-o", $exePath)
        & g++ @cmdArgs
        if ($LASTEXITCODE -ne 0) {
            Write-Host "  [FAILED COMPILE] $ExeName" -ForegroundColor Red
            exit 1
        }
    }

    Write-Host "  [Running] $Name..." -ForegroundColor Yellow
    if ($Xml) {
        $xmlPath = "$ReportDir\junit_$ExeName.xml"
        & ".\$exePath" -r junit -o $xmlPath
    } else {
        & ".\$exePath"
    }

    if ($LASTEXITCODE -ne 0) {
        Write-Host "  [TEST FAILED] $Name (Exit Code: $LASTEXITCODE)" -ForegroundColor Red
        exit $LASTEXITCODE
    } else {
        Write-Host "  [PASSED] $Name" -ForegroundColor Green
    }
}

# ----------------- TIER L0 (Unit Tests) -----------------
if ($Tier -eq "all" -or $Tier -eq "l0") {
    Write-Host "`n--- Running Tier L0: Unit Tests ---" -ForegroundColor Magenta
    Run-Suite "L0 Seat Tests" "tests\unit\core\test_Seat.cpp" @("src\core\Seat.cpp", "src\core\Aircraft.cpp") "test_Seat"
    Run-Suite "L0 Aircraft Tests" "tests\unit\core\test_Aircraft.cpp" @("src\core\Aircraft.cpp", "src\core\Seat.cpp") "test_Aircraft"
    Run-Suite "L0 Flight Tests" "tests\unit\core\test_Flight.cpp" @("src\core\Flight.cpp", "src\core\Aircraft.cpp", "src\core\Seat.cpp", "src\crew\Pilot.cpp", "src\crew\FlightAttendent.cpp", "src\crew\ICrewMember.cpp", "src\utils\IdGenerator.cpp") "test_Flight"
    Run-Suite "L0 MaintenanceLog Tests" "tests\unit\core\test_MaintenanceLog.cpp" @("src\core\MaintenanceLog.cpp", "src\utils\IdGenerator.cpp") "test_MaintenanceLog"
    Run-Suite "L0 IUser & Roles Tests" "tests\unit\roles\test_IUser.cpp" $nonMainSrcs "test_IUser"
    Run-Suite "L0 Payment Tests" "tests\unit\payment\test_Payment.cpp" @("src\payment\IPayment.cpp", "src\payment\Cash.cpp", "src\payment\CreditCard.cpp", "src\payment\Paypal.cpp") "test_Payment"
    Run-Suite "L0 IdGenerator Tests" "tests\unit\utils\test_IdGenerator.cpp" @("src\utils\IdGenerator.cpp") "test_IdGenerator"
    Run-Suite "L0 JsonHandler Tests" "tests\unit\utils\test_JsonHandler.cpp" @("src\utils\JsonHandler.cpp") "test_JsonHandler"
    Run-Suite "L0 Repositories Tests" "tests\unit\repositories\test_Repositories.cpp" $nonMainSrcs "test_Repositories"
}

# ----------------- TIER L1 (Integration Tests) -----------------
if ($Tier -eq "all" -or $Tier -eq "l1") {
    Write-Host "`n--- Running Tier L1: Service & Integration Tests ---" -ForegroundColor Magenta
    Run-Suite "L1 ReservationService Tests" "tests\unit\integration\test_ReservationService_Final.cpp" $nonMainSrcs "test_ReservationService_Final"
    Run-Suite "L1 AuthService Tests" "tests\unit\integration\test_AuthService.cpp" $nonMainSrcs "test_AuthService"
    Run-Suite "L1 AdminOps Tests" "tests\unit\integration\test_AdminOps.cpp" $nonMainSrcs "test_AdminOps"
}

# ----------------- TIER L2 (System / UAT Tests) -----------------
if ($Tier -eq "all" -or $Tier -eq "l2") {
    Write-Host "`n--- Running Tier L2: End-to-End System UAT Tests ---" -ForegroundColor Magenta
    Run-Suite "L2 System UAT Tests" "tests\unit\integration\test_SystemUAT.cpp" $nonMainSrcs "test_SystemUAT"
}

Write-Host "`n================================================================" -ForegroundColor Cyan
Write-Host " ALL TESTS PASSED SUCCESSFULLY! (Deterministic & Idempotent)" -ForegroundColor Green
if ($Xml) {
    Write-Host " JUnit XML reports available under: $ReportDir\" -ForegroundColor Green
}
Write-Host "================================================================" -ForegroundColor Cyan
