#define CATCH_CONFIG_MAIN
#include "catch.hpp"
#include "utils/IdGenerator.hpp"
#include <unordered_set>
#include <string>

TEST_CASE("IdGenerator::generateId uniqueness", "[utils][IdGenerator]")
{
    SECTION("Generate 1000 unique IDs")
    {
        std::unordered_set<std::string> generated;
        const int count = 1000;

        for (int i = 0; i < count; ++i)
        {
            std::string id = IdGenerator::generateId();

            // Check if ID is 3 digits
            REQUIRE(id.length() == 3);

            // Check if ID is numeric
            for (char c : id)
            {
                REQUIRE(std::isdigit(c));
            }

            // Check for uniqueness
            auto result = generated.insert(id);
            REQUIRE(result.second == true); // Must be a new insertion
        }
        REQUIRE(generated.size() == count);
    }
}

TEST_CASE("IdGenerator::getRandomIATACode validity", "[utils][IdGenerator]")
{
    SECTION("Generated codes are from the approved list")
    {
        std::unordered_set<std::string> approved = {"EM", "AA", "MS", "EK", "QR"};
        for (int i = 0; i < 100; ++i)
        {
            std::string code = IdGenerator::getRandomIATACode();
            REQUIRE(approved.find(code) != approved.end());
        }
    }
}

TEST_CASE("IdGenerator::getRandomEngineerName validity", "[utils][IdGenerator]")
{
    SECTION("Generated names are from the approved list")
    {
        std::unordered_set<std::string> approved = {
            "James Miller", "Olivia Brown", "Ethan Johnson", "Ava Davis", "Noah Wilson"};
        for (int i = 0; i < 100; ++i)
        {
            std::string name = IdGenerator::getRandomEngineerName();
            REQUIRE(approved.find(name) != approved.end());
        }
    }
}
