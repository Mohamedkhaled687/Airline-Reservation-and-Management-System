#define CATCH_CONFIG_MAIN
#include "catch.hpp"
#include "roles/IUser.hpp"
#include "roles/Passenger.hpp"
#include "roles/BookingAgent.hpp"
#include "roles/Administrator.hpp"

TEST_CASE("User & Role Unit Tests [FRS-2.1][FRS-2.2][FRS-2.3][L0]", "[user][L0]") {
    SECTION("Password Hashing and Verification") {
        std::string plain = "Secret123!";
        std::string hashed = IUser::hashPassword(plain);

        REQUIRE(!hashed.empty());
        REQUIRE(hashed != plain);

        // Deterministic hashing
        REQUIRE(IUser::hashPassword(plain) == hashed);

        Passenger p("alice", plain);
        REQUIRE(p.getPasswordHash() == hashed);
        REQUIRE(p.verifyPassword("Secret123!") == true);
        REQUIRE(p.verifyPassword("WrongPassword") == false);
        REQUIRE(p.verifyPassword("") == false);
    }

    SECTION("Role Distinctions and Attributes") {
        Passenger passenger("john", "P101", "pass1");
        REQUIRE(passenger.getRole() == Roles::Passenger);
        REQUIRE(passenger.getRoleStr() == "Passenger");
        REQUIRE(passenger.getId() == "P101");
        REQUIRE(passenger.getUserName() == "john");

        BookingAgent agent("agent007", "B202", "pass2");
        REQUIRE(agent.getRole() == Roles::BookingAgent);
        REQUIRE(agent.getRoleStr() == "BookingAgent");
        REQUIRE(agent.getId() == "B202");
        REQUIRE(agent.getUserName() == "agent007");

        Administrator admin("superuser", "A303", "pass3");
        REQUIRE(admin.getRole() == Roles::Administrator);
        REQUIRE(admin.getRoleStr() == "Administrator");
        REQUIRE(admin.getId() == "A303");
        REQUIRE(admin.getUserName() == "superuser");
    }

    SECTION("Polymorphic Serialization and Deserialization") {
        Passenger p("bob", "P555", "hashed_pwd");
        json jp = p.toJson();
        REQUIRE(jp["userId"] == "P555");
        REQUIRE(jp["username"] == "bob");
        REQUIRE(jp["role"] == "Passenger");
        REQUIRE(jp["passwordHash"] == "hashed_pwd");

        auto restoredPassenger = IUser::fromJson(jp);
        REQUIRE(restoredPassenger != nullptr);
        REQUIRE(restoredPassenger->getRole() == Roles::Passenger);
        REQUIRE(restoredPassenger->getUserName() == "bob");
        REQUIRE(restoredPassenger->getId() == "P555");

        BookingAgent b("agentX", "B777", "agent_pwd");
        json jb = b.toJson();
        auto restoredAgent = IUser::fromJson(jb);
        REQUIRE(restoredAgent != nullptr);
        REQUIRE(restoredAgent->getRole() == Roles::BookingAgent);
        REQUIRE(restoredAgent->getUserName() == "agentX");

        Administrator a("boss", "A999", "admin_pwd");
        json ja = a.toJson();
        auto restoredAdmin = IUser::fromJson(ja);
        REQUIRE(restoredAdmin != nullptr);
        REQUIRE(restoredAdmin->getRole() == Roles::Administrator);
        REQUIRE(restoredAdmin->getUserName() == "boss");
    }
}
