# API Reference

This document describes the primary internal interfaces and service methods used to drive the system logic.

## 1. AuthenticationManager

Handles user identity and session management.

### `login(Roles role, string username, string password)`

- **Purpose**: Validates credentials against the corresponding role repository.
- **Returns**: `std::shared_ptr<IUser>` on success, `nullptr` on failure.
- **Logic**: Hashes the provided password and compares it with the stored hash.

### `signIn(Roles role, string username, string password)`

- **Purpose**: Creates a new user account in the system.
- **Returns**: The newly created `IUser` object.

## 2. ReservationService

The central hub for business logic regarding flight bookings.

### `reserve(passenger, flight, seat, payment, [agent])`

- **Purpose**: Orchestrates the creation of a reservation.
- **Pre-conditions**: Seat must be available; Payment must be processed successfully.
- **Post-conditions**: Reservation is saved to `reservations.json`; Seat status is updated to `reserved`.
- **Returns**: `std::shared_ptr<Reservation>` if successful.

### `checkIn(actor, reservation)`

- **Purpose**: Marks a reservation as "Checked In".
- **Validation**: Strictly restricted to the specific Passenger who owns the reservation. Booking Agents and other users are denied access.

### `cancelReservation(actor, reservation)`

- **Purpose**: Frees up a seat and removes a reservation.
- **Validation**: Verifies that the `actor` has the authority to cancel the specific reservation.

### `modifyReservation(actor, reservation, newSeat)`

- **Purpose**: Changes the assigned seat of an existing reservation to a new seat on the same flight.
- **Validation**: Verifies that the `actor` is either the reservation's Passenger or the Booking Agent who created it; ensures the reservation is not cancelled and the flight is neither `Cancelled` nor `Completed`; confirms `newSeat` belongs to the same flight, is available, and matches the original seat class.
- **Post-conditions**: Frees the old seat and marks `newSeat` as unavailable in `flights.json`; updates the reservation's `seatId` in `reservations.json`.
- **Returns**: `true` if the reservation is successfully modified, or `false` if validation or persistence fails.

## 3. IRepository Interface

Standardized data access methods used by all repositories.

| Method                 | Description                                         |
| ---------------------- | --------------------------------------------------- |
| `add(json)`            | Appends a new object to the JSON file.              |
| `updateById(id, json)` | Finds an object by ID and updates its fields.       |
| `removeById(id)`       | Deletes an object from the storage.                 |
| `findById(id)`         | Retrieves a single object by its unique identifier. |
| `getAll()`             | Returns a list of all objects in the repository.    |
