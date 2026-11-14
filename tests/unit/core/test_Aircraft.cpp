#define CATCH_CONFIG_MAIN
#include "catch.hpp"
#include "core/Aircraft.hpp"
#include "core/Seat.hpp"

TEST_CASE("Aircraft Unit Tests [FRS-1.2][FRS-1.3][L0]", "[aircraft][L0]") {
    SECTION("Aircraft Creation & Seat Partitioning Math") {
        auto aircraft = Aircraft::creat("Boeing 737", 100);
        REQUIRE(aircraft != nullptr);
        REQUIRE(aircraft->getModelName() == "Boeing 737");

        const auto& seats = aircraft->getSeats();
        REQUIRE(seats.size() == 100);

        int firstCount = 0;
        int businessCount = 0;
        int economyCount = 0;

        for (const auto& s : seats) {
            REQUIRE(s != nullptr);
            REQUIRE(s->isAvailableSeat() == true);
            if (s->getSeatClass() == SeatClass::First) {
                firstCount++;
                REQUIRE(s->getSeatPrice() == 500);
            } else if (s->getSeatClass() == SeatClass::Business) {
                businessCount++;
                REQUIRE(s->getSeatPrice() == 350);
            } else if (s->getSeatClass() == SeatClass::Economy) {
                economyCount++;
                REQUIRE(s->getSeatPrice() == 200);
            }
        }

        // 10% ceil = 10 -> rounded to full rows of 4 = 8
        REQUIRE(firstCount == 8);
        // 25% ceil = 25 -> rounded to full rows of 6 = 24
        REQUIRE(businessCount == 24);
        // Remainder = 100 - 8 - 24 = 68
        REQUIRE(economyCount == 68);
    }

    SECTION("Seat Lookup by ID and Availability Check") {
        auto aircraft = Aircraft::creat("Airbus A320", 50);
        REQUIRE(aircraft->hasAvailableSeat() == true);

        auto seat1A = aircraft->getSeatById("1A");
        REQUIRE(seat1A != nullptr);
        REQUIRE(seat1A->getSeatID() == "1A");
        REQUIRE(seat1A->getSeatClass() == SeatClass::First);

        // Invalid lookup returns nullptr
        REQUIRE(aircraft->getSeatById("") == nullptr);
        REQUIRE(aircraft->getSeatById("99Z") == nullptr);

        // Mutating seat availability reflects in hasAvailableSeat
        for (const auto& s : aircraft->getSeats()) {
            s->setAvailability(false);
        }
        REQUIRE(aircraft->hasAvailableSeat() == false);

        seat1A->setAvailability(true);
        REQUIRE(aircraft->hasAvailableSeat() == true);
    }

    SECTION("Aircraft Serialization and Deserialization") {
        auto aircraft = Aircraft::creat("Embraer 190", 40);
        auto s1 = aircraft->getSeatById("1A");
        REQUIRE(s1 != nullptr);
        s1->setAvailability(false);

        json j = aircraft->toJson();
        REQUIRE(j.contains("modelName"));
        REQUIRE(j["modelName"] == "Embraer 190");
        REQUIRE(j.contains("seats"));

        auto restored = Aircraft::fromJson(j);
        REQUIRE(restored != nullptr);
        REQUIRE(restored->getModelName() == "Embraer 190");
        REQUIRE(restored->getSeats().size() == aircraft->getSeats().size());

        auto restoredSeat1A = restored->getSeatById("1A");
        REQUIRE(restoredSeat1A != nullptr);
        REQUIRE(restoredSeat1A->isAvailableSeat() == false);
    }
}
