#ifndef PATH_CONFIG_HPP
#define PATH_CONFIG_HPP

#include <string>

class PathConfig {
private:
    static inline std::string dataDir = "data";

public:
    static void setDataDir(const std::string& dir) { dataDir = dir; }
    static const std::string& getDataDir() { return dataDir; }

    static std::string getPath(const std::string& filename) {
        if (dataDir.empty()) {
            return filename;
        }
        if (dataDir.back() == '/' || dataDir.back() == '\\') {
            return dataDir + filename;
        }
        return dataDir + "/" + filename;
    }

    static std::string getFlightsPath()         { return getPath("flights.json"); }
    static std::string getReservationsPath()    { return getPath("reservations.json"); }
    static std::string getPassengersPath()      { return getPath("passengers.json"); }
    static std::string getBookingAgentsPath()   { return getPath("bookingAgents.json"); }
    static std::string getAdministratorsPath()  { return getPath("administrators.json"); }
    static std::string getAircraftsPath()       { return getPath("aircrafts.json"); }
    static std::string getMaintenanceLogsPath() { return getPath("maintenanceLogs.json"); }
    static std::string getReportsDir()          { return getPath("reports"); }
};

#endif // PATH_CONFIG_HPP
