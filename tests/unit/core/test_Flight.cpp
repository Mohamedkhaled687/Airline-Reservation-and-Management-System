#define CATCH_CONFIG_MAIN
#include "catch.hpp"
#include "core/Flight.hpp"
#include "core/Aircraft.hpp"
#include "crew/Pilot.hpp"
#include "crew/FlightAttendent.hpp"

TEST_CASE("Flight Unit Tests [FRS-1.4][FRS-1.5][L0]", "[flight][L0]") {
    auto aircraft = Aircraft::creat("Boeing 777", 60);

    SECTION("Flight Construction and Field Accessors") {
        Flight flight("FL100", "JFK", "LHR", "2026-12-01 08:00", "2026-12-01 16:00", aircraft, FlightStatus::Scheduled, "B2");

        REQUIRE(flight.getFlightNumber() == "FL100");
        REQUIRE(flight.getOrigin() == "JFK");
        REQUIRE(flight.getDestination() == "LHR");
        REQUIRE(flight.getDepartureDateTimeString() == "2026-12-01 08:00");
        REQUIRE(flight.getArrivalDateTimeString() == "2026-12-01 16:00");
        REQUIRE(flight.getStatus() == FlightStatus::Scheduled);
        REQUIRE(flight.getStatusStr() == "Scheduled");
        REQUIRE(flight.getGate() == "B2");
        REQUIRE(flight.getAircraft() == aircraft);
        REQUIRE(flight.getAvailableSeatsCount() == 60);
    }

    SECTION("DateTime Parsing and Formatting") {
        std::string dtStr = "2026-11-20 14:30";
        auto tp = Flight::parseDateTime(dtStr);
        std::string formatted = Flight::formatDateTime(tp);
        REQUIRE(formatted == dtStr);

        std::string hm = Flight::formatTimeHM(tp);
        REQUIRE(hm == "14:30");
    }

    SECTION("Flight Serialization and Deserialization with Crew") {
        Flight flight("FL200", "CAI", "DXB", "2026-12-10 12:00", "2026-12-10 16:00", aircraft, FlightStatus::Delayed, "C4");

        json j = flight.toJson();
        REQUIRE(j["flightNumber"] == "FL200");
        REQUIRE(j["origin"] == "CAI");
        REQUIRE(j["destination"] == "DXB");
        REQUIRE(j["status"] == "Delayed");
        REQUIRE(j["gate"] == "C4");

        Flight restored = Flight::fromJson(j);
        REQUIRE(restored.getFlightNumber() == "FL200");
        REQUIRE(restored.getOrigin() == "CAI");
        REQUIRE(restored.getDestination() == "DXB");
        REQUIRE(restored.getStatus() == FlightStatus::Delayed);
        REQUIRE(restored.getStatusStr() == "Delayed");
        REQUIRE(restored.getGate() == "C4");
        REQUIRE(restored.getAircraft() != nullptr);
        REQUIRE(restored.getAircraft()->getModelName() == "Boeing 777");
    }
}
