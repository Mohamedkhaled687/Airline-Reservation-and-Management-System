# Airline Reservation System

A console-based airline reservation application written in C++. Passengers can create accounts and manage travel reservations, while booking agents and administrators access role-based workflows for airline operations.

## Requirements

- GNU Make
- `g++` with C++17 support
- Linux, macOS, or a compatible Unix-like shell (such as WSL on Windows)

## Build and run

From the project root, run:

```sh
make
make run
```

The executable is created at `bin/AirlineReservationSystem`. You can also build and run it in one step with `make run`.

Run the application from the project root so it can access the JSON files in `data/`.

## Testing Framework

The project employs a tiered testing strategy to ensure high reliability:

### Testing Tiers

- **L0 (Unit Tests):** Isolated logic tests (IdGenerator, Seat, Payment).
- **L1 (Integration Tests):** Business rule verification via `ReservationService` and mocked repositories.
- **L2 (System Tests/UAT):** End-to-end user journeys (Sign-up $\rightarrow$ Book $\rightarrow$ Persist).

### How to Run Tests

Tests are implemented using the **Catch2** framework (v2.13.10) with full JUnit XML export capabilities for CI/CD:

```powershell
# Run full suite (L0, L1, L2) and export JUnit XML reports
powershell -ExecutionPolicy Bypass -File .\run_tests.ps1 -Xml

# Run specific tiers
.\run_tests.ps1 -Tier l0
.\run_tests.ps1 -Tier l1
.\run_tests.ps1 -Tier l2
```

Alternatively, use `make`:
```sh
make test-all   # Run all 3 tiers
make test-l0    # Run 9 Tier L0 unit suites
make test-l1    # Run 3 Tier L1 integration suites
make test-l2    # Run Tier L2 System UAT suite
make test-xml   # Generate JUnit XML reports in reports/
```

### CI/CD & Automated Agentic Debugging (AFRP)

The testbed includes a fully standardized **Jenkins CI/CD** pipeline and an **AFRP adapter manifest**:
- **Pipeline:** [`Jenkinsfile`](/Jenkinsfile) executes a 6-stage regression pipeline and triggers a generic failure hook passing standard metadata.
- **Manifest:** [`afrp.config.json`](/afrp.config.json) defines project language, toolchain, paths, and commands in a declarative format.
- **Setup Guide:** See [Jenkins CI/CD & AFRP Onboarding Guide](/docs/jenkins_setup.md) for full configuration steps.
- **Traceability:** See [Bi-Directional Traceability Matrix](/docs/traceability_matrix.md) mapping all functional requirements to tests.

### Regression Status

The testbed achieves a **100% passing baseline (5,746 assertions across 13 test suites)** with zero test flakiness and zero pollution of production `data/` files. See the comprehensive [Testing Report](/tests/Testing_Report.md) for full metrics.

## Clean build files

```sh
make clean
```

This removes the generated `build/` and `bin/` directories.
