# 🚀 Jenkins CI/CD Integration & AFRP Universal Onboarding Guide

**Testbed Project:** Airline Reservation and Management System  
**Toolchain:** MSYS2 UCRT64 (`g++ -std=c++17`, `mingw32-make`) | Test Runner: Catch2 v2.13.10  
**CI Architecture:** Decoupled 4-Layer Plug-and-Play Contract for AFRP (Automated Failure Resolution Platform)

---

## 1. Architectural Design: Plug-and-Play Modularity

To allow AFRP (our trigger-based agentic debugging and regression-resolution system) to integrate seamlessly with **any** repository without rewriting project-specific Jenkins pipelines, the system is partitioned into four decoupled layers:

```mermaid
flowchart TD
    subgraph Layer1["Layer 1: Repository CI (Jenkinsfile)"]
        J1[Preflight Check] --> J2[Build Production Binary]
        J2 --> J3[Tier L0: Unit Tests]
        J3 --> J4[Tier L1: Integration Tests]
        J4 --> J5[Tier L2: System UAT Tests]
        J5 --> J6[Verify Data Isolation]
    end

    subgraph Artifacts["Standardized Artifact Layout"]
        A1["reports/*.xml (JUnit)"]
        A2["reports/logs/*.log"]
        A3["reports/dumps/"]
    end

    subgraph Layer2["Layer 2: Adapter Manifest"]
        M1["afrp.config.json<br/>(Declarative Project Metadata)"]
    end

    subgraph Layer3["Layer 3: Universal AFRP Hook Middleware"]
        H1["AFRP Universal Hook Script<br/>(Generic CLI Arguments)"]
    end

    subgraph Layer4["Layer 4: Agentic Resolution Loop"]
        L4["AFRP AI Agent<br/>(Reads config, parses XML/logs, plans & fixes bug)"]
    end

    %% Connections
    J2 -.->|logs| A2
    J3 -.->|XML & logs| A1 & A2
    J4 -.->|XML & logs| A1 & A2
    J5 -.->|XML & logs| A1 & A2

    J6 -->|All Passed| S[Build SUCCESS: Green Baseline]
    
    J2 -->|Build Failure| F[Build FAILURE]
    J3 -->|L0 Failure| F
    J4 -->|L1 Failure| F
    J5 -->|L2 Failure| F
    J6 -->|Isolation Breach| F

    F -->|post failure trigger| H1
    H1 -->|Reads| M1
    H1 -->|Collects| Artifacts
    H1 -->|Dispatches Context| L4
    L4 -->|Injects Fix & Re-runs CI| Layer1
```

### The 4 Layers Explained:
1. **Layer 1: Project-Specific `Jenkinsfile`:**
   - Defines build and test stages for this repository.
   - Preserves strict exit-code fidelity (compiler errors, assertion failures, or runtime crashes fail the stage immediately).
   - Directs all test outputs into standardized paths (`reports/*.xml`, `reports/logs/*.log`, `reports/dumps/`).
   - Contains **zero C++-specific failure parsing or agent logic**. On failure, it triggers one generic external hook passing standard Jenkins metadata.
2. **Layer 2: Declarative Project Manifest (`afrp.config.json`):**
   - A single JSON file at the repository root describing the project's language, toolchain, directories, build/test commands, and artifact globs.
   - Completely decouples the CI pipeline from the agent's internal workings.
3. **Layer 3: Universal AFRP Hook Middleware:**
   - A generic script (e.g., Python CLI) invoked by Jenkins on failure.
   - Receives only generic parameters: `--job`, `--build-number`, `--build-url`, `--workspace`, `--commit`, and `--config afrp.config.json`.
   - Reads `afrp.config.json` to discover where the source code, tests, and logs live.
4. **Layer 4: Agentic Loop (AFRP Core):**
   - Ingests the JUnit XML failures, stage logs, and `docs/requirements.md` specifications.
   - Formulates hypotheses, locates failing symbols, applies minimal fixes, and validates regression resolution.

---

## 2. Onboarding Any Other Project to AFRP

Any project—regardless of language or framework (Python, Java, Go, Rust, TypeScript, C++)—can be onboarded to AFRP in 3 simple steps:

### Step 1: Standardize Artifact Output Paths
Configure your test runner to emit results into:
- `reports/*.xml`: Standard JUnit-compatible XML test reports.
- `reports/logs/*.log`: Per-stage console or compiler logs.
- `reports/dumps/`: Core dumps or crash dumps (if applicable).

### Step 2: Add `afrp.config.json` to Repository Root
Create `afrp.config.json` describing your project:
```json
{
  "schema_version": "1.0",
  "project": {
    "name": "<your-project-name>",
    "language": "python|java|typescript|cpp|go|rust",
    "toolchain": "<toolchain-identifier>",
    "test_framework": "pytest|junit|jest|catch2"
  },
  "paths": {
    "docs_dir": "docs",
    "traceability_matrix": "docs/traceability_matrix.md",
    "src_dirs": ["src"],
    "test_dirs": ["tests"]
  },
  "commands": {
    "build": "<command-to-build>",
    "test_all": "<command-to-run-tests-with-junit-xml>"
  },
  "artifacts": {
    "junit_xml_glob": "reports/*.xml",
    "logs_dir": "reports/logs",
    "dumps_dir": "reports/dumps"
  }
}
```

### Step 3: Add Generic Failure Hook in `Jenkinsfile`
Include the standard thin failure trigger in `post { failure { ... } }`:
```groovy
post {
    always {
        junit allowEmptyResults: true, testResults: 'reports/*.xml'
        archiveArtifacts artifacts: 'reports/**/*', allowEmptyArchive: true
    }
    failure {
        script {
            if (params.ENABLE_AFRP_HOOK) {
                powershell """
                    & ${params.AFRP_HOOK_CMD} `
                        --job '${env.JOB_NAME}' `
                        --build-number '${env.BUILD_NUMBER}' `
                        --build-url '${env.BUILD_URL}' `
                        --workspace '${env.WORKSPACE}' `
                        --commit '${env.GIT_COMMIT ?: "HEAD"}' `
                        --config 'afrp.config.json'
                """
            }
        }
    }
}
```

---

## 3. Windows Jenkins Agent Prerequisites & Setup

### Prerequisites
1. **Operating System:** Windows 10/11 or Windows Server with PowerShell 5.1+.
2. **Toolchain:** MSYS2 UCRT64 installed at `C:\msys64\ucrt64\bin` (containing `g++.exe`, `mingw32-make.exe`).
3. **Git:** Git for Windows installed and in system `PATH`.
4. **Jenkins Server / Agent:** Jenkins 2.387+ with the following plugins installed:
   - **Pipeline** (`workflow-aggregator`)
   - **JUnit Plugin** (`junit`)
   - **Git Plugin** (`git`)
   - **PowerShell Plugin** (`powershell`)
   - **Timestamper** (`timestamper`)
   - **AnsiColor** (`ansicolor`)

---

## 4. Configuring the Jenkins Pipeline Job

1. Open your Jenkins Dashboard and select **New Item**.
2. Enter item name: `Airline-Reservation-System-CI`.
3. Select **Pipeline** and click **OK**.
4. In the Job Configuration page:
   - Check **This project is parameterized** (parameters from `Jenkinsfile` will automatically register after the first build).
   - Under **Pipeline**, set **Definition** to `Pipeline script from SCM`.
   - Set **SCM** to `Git`.
   - Set **Repository URL** to your repository URL or local repository path (e.g. `file:///C:/Users/youss/OneDrive/Desktop/Kolya/Senior2/GP/AFRP/Airline-Reservation-and-Management-System`).
   - Set **Branch Specifier** to `*/main` (or active branch).
   - Set **Script Path** to `Jenkinsfile`.
5. Click **Save**.

### Configurable Pipeline Parameters
When executing **Build with Parameters**, you can customize:
- `MSYS2_UCRT_BIN` (Default: `C:\msys64\ucrt64\bin`): Location of `g++` and `mingw32-make`.
- `RUN_CLEAN_BUILD` (Default: `true`): Cleans `build/` and `bin/` before compiling production target.
- `ENABLE_AFRP_HOOK` (Default: `false`): Enables external agentic failure dispatch. Leave `false` during baseline verification; enable once AFRP hook middleware is deployed.
- `AFRP_HOOK_CMD` (Default: `python C:/afrp/afrp_hook.py`): Path to universal AFRP hook CLI.

---

## 5. Pipeline Stages & Execution Flow

| Stage | Name | Action | Log File | Failure Handling |
| :---: | :--- | :--- | :--- | :--- |
| **1** | **Preflight & Environment** | Checks `g++`, `git`, validates `afrp.config.json`, cleans `reports/` | Console | Fails fast on invalid configuration |
| **2** | **Build Production Binary** | Compiles `bin/AirlineReservationSystem.exe` | `reports/logs/build.log` | Fails fast on compiler/linker errors |
| **3** | **Tier L0: Unit Tests** | Executes 9 fast unit suites (Seat, Aircraft, Flight, Repos, etc.) | `reports/logs/l0.log` | Fails stage & pipeline; proceeds to L1/L2 for full visibility |
| **4** | **Tier L1: Integration Tests** | Executes 3 service suites (ReservationService, AuthService, AdminOps) | `reports/logs/l1.log` | Fails stage & pipeline; proceeds to L2 |
| **5** | **Tier L2: System UAT Tests** | Executes end-to-end user journey simulation | `reports/logs/l2.log` | Fails stage & pipeline |
| **6** | **Verify Data Isolation** | Runs `git diff --exit-code data/` | Console | Fails pipeline if production data was mutated |
| **Post** | **Artifact Publishing** | Publishes JUnit XMLs (`reports/*.xml`) and archives logs/dumps/config | Jenkins UI | Always executes |

---

## 6. Verifying Baseline Green Build

To verify your Jenkins setup:
1. Click **Build Now** (or **Build with Parameters** $\rightarrow$ **Build**).
2. The pipeline will execute all 6 stages sequentially.
3. Upon completion:
   - **Status:** 🟢 **SUCCESS** (All stages green).
   - **Test Results:** Navigate to **Test Result** in Jenkins to see 13 test suites and 5,746 passing assertions with 0 failures.
   - **Artifacts:** Navigate to **Build Artifacts** to inspect archived `reports/logs/*.log`, `reports/*.xml`, and `afrp.config.json`.
   - **Data Integrity:** Production `data/*.json` files remain completely untouched.

---

## 7. Local PowerShell & CLI Verification (Without Jenkins)

You can verify the entire CI pipeline locally at any time:

```powershell
# 1. Run all test tiers and generate JUnit XML reports:
powershell -ExecutionPolicy Bypass -File .\run_tests.ps1 -Xml

# 2. Run a specific tier:
.\run_tests.ps1 -Tier l0 -Xml
.\run_tests.ps1 -Tier l1 -Xml
.\run_tests.ps1 -Tier l2 -Xml

# 3. Verify data isolation:
git diff --exit-code data/

# 4. Check generated reports:
Get-ChildItem reports\*.xml
Get-ChildItem reports\logs\*.log
```
