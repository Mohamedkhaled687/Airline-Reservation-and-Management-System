# Data Model & Schema

This document defines the data structures used for persistence in the `data/` directory. All data is stored in JSON format.

## 1. User Schemas
Users are split into three files based on their roles to optimize lookup and access control.

### Passengers (`passengers.json`)
| Field | Type | Description |
|---|---|---|
| `userId` | String (3-digit integers with prefixes) | Unique identifier for the passenger |
| `username` | String | Unique login name |
| `passwordHash` | String | standard hashed password |
| `role` | Enum | Always `Passenger` |

### Booking Agents (`bookingAgents.json`)
Same schema as Passengers, but `role` is `BookingAgent`.

### Administrators (`administrators.json`)
Same schema as Passengers, but `role` is `Administrator`.

## 2. Flight & Aircraft Schemas

### Aircraft (`aircrafts.json`)
| Field | Type | Description |
|---|---|---|
| `modelName` | String | The aircraft model (e.g., Boeing 747) |
| `totalSeats` | Integer | Total capacity of the aircraft |
| `seats` | Array | List of `Seat` objects containing `seatId`, `class` (Economy/Business/First), and `isReserved` status |

### Flights (`flights.json`)
| Field | Type | Description |
|---|---|---|
| `flightNumber` | String | Unique flight identifier |
| `origin` | String | Departure city/airport |
| `destination` | String | Arrival city/airport |
| `departure` | String | ISO 8601 formatted departure time |
| `arrival` | String | ISO 8601 formatted arrival time |
| `status` | Enum | Scheduled, Delayed, Cancelled, Completed |
| `gate` | String | Assigned departure gate |
| `pilot` | Object | Object containing the Pilot's information: `name` and `id` |
| `flightAttendant` | Object | Object containing the Flight Attendant's information: `name` and `id` |
| `aircraft` | Object | Embedded Object containing the Aircraft's information: `modelName`, `totalSeats`, and `seats` |

## 3. Reservation Schema (`reservations.json`)
| Field | Type | Description |
|---|---|---|
| `reservationId` | String (3-digit integers with prefixes) | Unique reservation identifier |
| `passengerId` | String | Link to `Passenger.userId` |
| `flightNumber` | String | Link to `Flight.flightNumber` |
| `seatId` | String | Link to `Seat.seatId` |
| `paymentMethod` | Enum | Cash, CreditCard, PayPal |
| `amount` | Double | Total price paid |
| `bookingAgentId` | String (Optional) | Link to `BookingAgent.userId` if booked via agent |

## 4. Maintenance Logs (`maintenanceLogs.json`)
| Field | Type | Description |
|---|---|---|
| `logId` | String (3-digit integers with prefixes) | Unique log identifier |
| `aircraftModel` | String | Link to `Aircraft.modelName` |
| `description` | String | Details of the maintenance work performed |
| `engineerName` | String | Name of the technician responsible |
