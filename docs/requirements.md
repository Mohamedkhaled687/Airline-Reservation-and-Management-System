# Project Requirements

This document outlines the Functional and Non-Functional Requirements for the Airline Reservation and Management System.

## Functional Requirements (FRS)

### 1. User Management & Authentication
- **Account Creation**: Passengers and Booking Agents must be able to sign up for accounts.
- **Authentication**: The system must support secure login/logout for all user roles (Administrator, Booking Agent, Passenger).
- **Role-Based Access Control (RBAC)**: Access to specific features must be restricted based on the user's role.
- **Password Security**: Passwords must be hashed before being stored in the system.

### 2. Flight & Aircraft Management (Administrator)
- **Flight Operations**: Administrators must be able to create, update, and delete flights.
- **Aircraft Management**: Ability to manage the fleet of aircraft, including adding new aircraft and defining seat configurations.
- **Crew Assignment**: Administrators must be able to assign Pilots and Flight Attendants to specific flights.
- **Flight Status Control**: Ability to update flight status (e.g., Scheduled, Delayed, Cancelled, Completed).
- **Maintenance Logging**: Ability to log maintenance activities for specific aircraft.

### 3. Reservation & Booking (Passenger & Booking Agent)
- **Flight Search**: Passengers and Booking Agents must be able to search for available flights based on origin, destination, and date.
- **Seat Selection**: Users must be able to view available seats by class and select a specific seat for reservation.
- **Booking Process**: The system must support making reservations, associating them with a passenger and a flight.
- **Payment Integration**: Support for multiple payment methods (Cash, Credit Card, PayPal).
- **Reservation Modification**: Ability to modify existing reservations by changing seats, provided the new seat is available and within the exact same seat class on the same scheduled flight.
- **Cancellation**: Ability to cancel reservations.
- **Check-In**: Passengers must be able to perform digital check-in on their confirmed reservations (restricted strictly to the owning passenger; booking agents and third parties are denied).

### 4. Reporting (Administrator)
- **Operational Reports**: Generation of reports regarding flight and reservation operations for a given month/year.
- **Maintenance Reports**: Generation of reports summarizing aircraft maintenance logs.
- **User Activity Reports**: Tracking and reporting on system usage and user activities.

## Non-Functional Requirements (NFRs)

### 1. Persistence
- **Data Storage**: All system data (users, flights, aircraft, reservations) must be persisted using JSON files to ensure data is maintained across sessions.
- **Data Integrity**: The system should ensure that data is correctly serialized and deserialized using a standard format (nlohmann/json).

### 2. Security
- **Credential Protection**: Plain-text passwords must never be stored.
- **Access Validation**: The system must validate the identity and role of the actor before allowing sensitive operations (e.g., modifying a reservation).

### 3. Usability
- **Interface**: The system provides a structured console-based menu system for intuitive navigation.
- **Feedback**: The system should provide clear error messages for failed logins or invalid inputs.

### 4. Maintainability
- **Modularity**: Use of interface-based design (e.g., `IUser`, `IPayment`, `IRepository`) to allow for easy extension of roles, payment methods, or storage backends.
- **Build System**: Use of a `Makefile` for standardized building and execution across compatible environments.
