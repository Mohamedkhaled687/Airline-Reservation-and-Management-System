#define CATCH_CONFIG_MAIN
#include "catch.hpp"
#include "core/MaintenanceLog.hpp"

TEST_CASE("MaintenanceLog Unit Tests [FRS-1.6][L0]", "[maintenance_log][L0]") {
    SECTION("MaintenanceLog Construction and Attributes") {
        MaintenanceLog log("Boeing 737", "Engine inspection and oil replacement");
        REQUIRE(log.getAircraftName() == "Boeing 737");
        REQUIRE(log.gatDescription() == "Engine inspection and oil replacement");
        REQUIRE(log.getLogId().rfind("LOG", 0) == 0); // starts with "LOG"
        REQUIRE(log.getEngineerName().rfind("Eng/ ", 0) == 0); // starts with "Eng/ "
    }

    SECTION("MaintenanceLog Serialization and Deserialization") {
        MaintenanceLog log("Airbus A350", "Hydraulic check");
        json j = log.toJson();

        REQUIRE(j["logId"] == log.getLogId());
        REQUIRE(j["aircraftModel"] == "Airbus A350");
        REQUIRE(j["description"] == "Hydraulic check");
        REQUIRE(j["engineerName"] == log.getEngineerName());

        MaintenanceLog restored = MaintenanceLog::fromJson(j);
        REQUIRE(restored.getLogId() == log.getLogId());
        REQUIRE(restored.getAircraftName() == "Airbus A350");
        REQUIRE(restored.gatDescription() == "Hydraulic check");
        REQUIRE(restored.getEngineerName() == log.getEngineerName());
    }
}
