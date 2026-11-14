# ==============================
# Airline Reservation System Makefile
# ==============================

# Compiler and flags
CXX := g++
CXXFLAGS := -std=c++17 -Wall -Wextra

# Project directories
SRC_DIR := src
INCLUDE_DIR := include
BUILD_DIR := build
BIN_DIR := bin
TARGET := $(BIN_DIR)/AirlineReservationSystem

# Explicit include flags (portable across Windows cmd, PowerShell, and bash)
INC_FLAGS := -Iinclude -Iinclude/core -Iinclude/crew -Iinclude/payment -Iinclude/reports -Iinclude/repositories -Iinclude/roles -Iinclude/system -Iinclude/utils -Ithird_party

# Add include flags to compiler flags
CXXFLAGS += $(INC_FLAGS)

# Portable source file discovery
SRCS := $(wildcard $(SRC_DIR)/*.cpp) $(wildcard $(SRC_DIR)/*/*.cpp)
OBJS := $(SRCS:$(SRC_DIR)/%.cpp=$(BUILD_DIR)/%.o)
NON_MAIN_SRCS := $(filter-out $(SRC_DIR)/main.cpp, $(SRCS))
NON_MAIN_OBJS := $(filter-out $(BUILD_DIR)/main.o, $(OBJS))

# Create directories automatically
$(shell mkdir -p $(BIN_DIR))
$(shell mkdir -p $(BUILD_DIR))

# Default target
all: $(TARGET)

# Link object files
$(TARGET): $(OBJS)
	@echo "🔗 Linking..."
	$(CXX) $(OBJS) -o $(TARGET)
	@echo "✅ Build complete: $(TARGET)"

# Compile source files
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.cpp
	@mkdir -p $(dir $@)
	@echo "🧩 Compiling $<..."
	$(CXX) $(CXXFLAGS) -c $< -o $@

# Run the program
run: all
	@echo
	@echo "🚀 Running Airline Reservation System..."
	@./$(TARGET)

# Clean build and binary files
clean:
	@echo "🧹 Cleaning..."
	rm -rf $(BUILD_DIR) $(BIN_DIR)
	@echo "🧼 Clean done."

# Rebuild everything
rebuild: clean all

# ==============================
# Regression Test Suites (Catch2)
# ==============================
TEST_REPORT_DIR := reports

# L0 Unit Tests
TEST_L0_SRCS := tests/unit/core/test_Seat.cpp \
                tests/unit/core/test_Aircraft.cpp \
                tests/unit/core/test_Flight.cpp \
                tests/unit/core/test_MaintenanceLog.cpp \
                tests/unit/roles/test_IUser.cpp \
                tests/unit/payment/test_Payment.cpp \
                tests/unit/utils/test_IdGenerator.cpp \
                tests/unit/utils/test_JsonHandler.cpp \
                tests/unit/repositories/test_Repositories.cpp

# L1 Integration Tests
TEST_L1_SRCS := tests/unit/integration/test_ReservationService_Final.cpp \
                tests/unit/integration/test_AuthService.cpp \
                tests/unit/integration/test_AdminOps.cpp

# L2 System / UAT Tests
TEST_L2_SRCS := tests/unit/integration/test_SystemUAT.cpp

$(TEST_REPORT_DIR):
	@mkdir -p $(TEST_REPORT_DIR)
	@mkdir -p $(TEST_REPORT_DIR)/logs
	@mkdir -p $(TEST_REPORT_DIR)/dumps

# Build and run L0 unit tests
test-l0: $(BIN_DIR)
	@echo "🧪 Running Tier L0 Unit Tests..."
	$(CXX) $(CXXFLAGS) tests/unit/core/test_Seat.cpp src/core/Seat.cpp src/core/Aircraft.cpp -o $(BIN_DIR)/test_Seat.exe && ./$(BIN_DIR)/test_Seat.exe
	$(CXX) $(CXXFLAGS) tests/unit/core/test_Aircraft.cpp src/core/Aircraft.cpp src/core/Seat.cpp -o $(BIN_DIR)/test_Aircraft.exe && ./$(BIN_DIR)/test_Aircraft.exe
	$(CXX) $(CXXFLAGS) tests/unit/core/test_Flight.cpp src/core/Flight.cpp src/core/Aircraft.cpp src/core/Seat.cpp src/crew/Pilot.cpp src/crew/FlightAttendent.cpp src/crew/ICrewMember.cpp src/utils/IdGenerator.cpp -o $(BIN_DIR)/test_Flight.exe && ./$(BIN_DIR)/test_Flight.exe
	$(CXX) $(CXXFLAGS) tests/unit/core/test_MaintenanceLog.cpp src/core/MaintenanceLog.cpp src/utils/IdGenerator.cpp -o $(BIN_DIR)/test_MaintenanceLog.exe && ./$(BIN_DIR)/test_MaintenanceLog.exe
	$(CXX) $(CXXFLAGS) tests/unit/roles/test_IUser.cpp $(NON_MAIN_SRCS) -o $(BIN_DIR)/test_IUser.exe && ./$(BIN_DIR)/test_IUser.exe
	$(CXX) $(CXXFLAGS) tests/unit/payment/test_Payment.cpp src/payment/IPayment.cpp src/payment/Cash.cpp src/payment/CreditCard.cpp src/payment/Paypal.cpp -o $(BIN_DIR)/test_Payment.exe && ./$(BIN_DIR)/test_Payment.exe
	$(CXX) $(CXXFLAGS) tests/unit/utils/test_IdGenerator.cpp src/utils/IdGenerator.cpp -o $(BIN_DIR)/test_IdGenerator.exe && ./$(BIN_DIR)/test_IdGenerator.exe
	$(CXX) $(CXXFLAGS) tests/unit/utils/test_JsonHandler.cpp src/utils/JsonHandler.cpp -o $(BIN_DIR)/test_JsonHandler.exe && ./$(BIN_DIR)/test_JsonHandler.exe
	$(CXX) $(CXXFLAGS) tests/unit/repositories/test_Repositories.cpp $(NON_MAIN_SRCS) -o $(BIN_DIR)/test_Repositories.exe && ./$(BIN_DIR)/test_Repositories.exe
	@echo "✅ All Tier L0 Unit Tests Passed!"

# Build and run L1 integration tests
test-l1: $(BIN_DIR)
	@echo "🧪 Running Tier L1 Integration Tests..."
	$(CXX) $(CXXFLAGS) tests/unit/integration/test_ReservationService_Final.cpp $(NON_MAIN_SRCS) -o $(BIN_DIR)/test_ReservationService_Final.exe && ./$(BIN_DIR)/test_ReservationService_Final.exe
	$(CXX) $(CXXFLAGS) tests/unit/integration/test_AuthService.cpp $(NON_MAIN_SRCS) -o $(BIN_DIR)/test_AuthService.exe && ./$(BIN_DIR)/test_AuthService.exe
	$(CXX) $(CXXFLAGS) tests/unit/integration/test_AdminOps.cpp $(NON_MAIN_SRCS) -o $(BIN_DIR)/test_AdminOps.exe && ./$(BIN_DIR)/test_AdminOps.exe
	@echo "✅ All Tier L1 Integration Tests Passed!"

# Build and run L2 system tests
test-l2: $(BIN_DIR)
	@echo "🧪 Running Tier L2 System UAT Tests..."
	$(CXX) $(CXXFLAGS) tests/unit/integration/test_SystemUAT.cpp $(NON_MAIN_SRCS) -o $(BIN_DIR)/test_SystemUAT.exe && ./$(BIN_DIR)/test_SystemUAT.exe
	@echo "✅ All Tier L2 System Tests Passed!"

# Run all test tiers
test-all: test-l0 test-l1 test-l2
	@echo "🎉 All Test Tiers (L0, L1, L2) Passed Successfully!"

# Jenkins CI/CD JUnit XML reporting
test-xml: $(BIN_DIR) $(TEST_REPORT_DIR)
	@echo "📊 Executing all test suites with JUnit XML reporting..."
	./$(BIN_DIR)/test_Seat.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_seat.xml
	./$(BIN_DIR)/test_Aircraft.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_aircraft.xml
	./$(BIN_DIR)/test_Flight.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_flight.xml
	./$(BIN_DIR)/test_MaintenanceLog.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_maintenance.xml
	./$(BIN_DIR)/test_IUser.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_user.xml
	./$(BIN_DIR)/test_Payment.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_payment.xml
	./$(BIN_DIR)/test_IdGenerator.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_id.xml
	./$(BIN_DIR)/test_JsonHandler.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_json.xml
	./$(BIN_DIR)/test_Repositories.exe -r junit -o $(TEST_REPORT_DIR)/junit_l0_repositories.xml
	./$(BIN_DIR)/test_ReservationService_Final.exe -r junit -o $(TEST_REPORT_DIR)/junit_l1_reservation.xml
	./$(BIN_DIR)/test_AuthService.exe -r junit -o $(TEST_REPORT_DIR)/junit_l1_auth.xml
	./$(BIN_DIR)/test_AdminOps.exe -r junit -o $(TEST_REPORT_DIR)/junit_l1_admin.xml
	./$(BIN_DIR)/test_SystemUAT.exe -r junit -o $(TEST_REPORT_DIR)/junit_l2_system.xml
	@echo "✅ All JUnit XML reports generated in $(TEST_REPORT_DIR)/"

.PHONY: all run clean rebuild test-l0 test-l1 test-l2 test-all test-xml
