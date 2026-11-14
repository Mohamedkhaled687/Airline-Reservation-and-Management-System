# Setup & Contribution Guide

This guide provides instructions for building, running, and extending the Airline Reservation and Management System.

## 1. Environment Setup
### Prerequisites
- **Compiler**: `g++` supporting C++17.
- **Build Tool**: `GNU Make`.
- **Dependencies**: `nlohmann/json` (included in `include/external`).
- **OS**: Linux, macOS, or Windows (via WSL/MinGW).

### Building the Project
Run the following command from the project root:
```sh
make
```
This compiles the source files and links them into the executable located at `bin/AirlineReservationSystem`.

### Running the Project
```sh
make run
```
**Note**: Always run the application from the root directory so it can resolve the paths to the `data/` folder.

## 2. Contribution Workflow

### Adding a New User Role
1. Create a new class inheriting from `IUser`.
2. Create a corresponding repository inheriting from `IRepository`.
3. Update `AuthenticationManager` to handle the new role.
4. Add a new menu function in `Menu` to handle the role's specific workflow.

### Adding a New Payment Method
1. Create a new class inheriting from `IPayment`.
2. Implement the `pay()`, `processRefund()`, and `finishRefund()` methods.
3. Update the `Menu` logic to allow users to select the new payment method.

### Modifying the Data Model
1. Update the `toJson()` and `fromJson()` methods in the relevant core class.
2. Update `docs/data_model.md` to reflect the change.
3. Ensure existing JSON files in `data/` are updated to match the new schema to avoid deserialization errors.

## 3. Testing Strategy
Currently, the system is validated via **manual integration testing**:
- **Scenario Testing**: Using the console menu to verify a complete "Booking $\rightarrow$ Check-in $\rightarrow$ Cancellation" flow.
- **Edge Case Testing**: Attempting to book an already reserved seat or logging in with incorrect credentials.

*Future Improvement*: extend the project's features and scope by integeration with real payment gateways, building interactive GUI for user interaction, or cnnection of DB storage units rather than JSON files.
