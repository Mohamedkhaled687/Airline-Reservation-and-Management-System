# Technical Architecture

This document describes the architectural design and technical implementation of the Airline Reservation and Management System.

## 1. High-Level Architecture
The system follows a layered architecture to separate concerns between the user interface, business logic, and data persistence.

### Layered Breakdown
- **Presentation Layer**: Handled by the `Menu` class. It manages user input/output and translates console interactions into service calls.
- **Service Layer**: Represented by `ReservationService` and `AuthenticationManager`. This layer contains the business rules (e.g., "can a passenger change their seat?").
- **Persistence Layer**: Implemented via the **Repository Pattern**. Repositories handle the serialization and deserialization of objects to JSON files using the `JsonHandler`.

## 2. Design Patterns Used

### Repository Pattern
To decouple the business logic from the data storage mechanism, the system uses an `IRepository` interface.
- **Implementation**: Each entity (Flight, Aircraft, User) has a corresponding repository (e.g., `FlightRepository`).
- **Benefit**: If the storage backend changes from JSON files to a SQL database, only the repository implementations need to be updated; the rest of the system remains untouched.

### Strategy Pattern (Payments)
Payment processing is handled via the `IPayment` interface.
- **Implementation**: Concrete strategies include `Cash`, `CreditCard`, and `PayPal`.
- **Benefit**: New payment methods can be added by creating a new class implementing `IPayment` without modifying the `ReservationService`.

### Factory-like Creation
The `Aircraft` class uses a static `creat()` method to ensure that aircraft are always instantiated with a correct seat configuration through a managed process.

## 3. System Component Diagram (Logical Flow)
`User` $\rightarrow$ `Menu` $\rightarrow$ `Service (Reservation/Auth)` $\rightarrow$ `Repository` $\rightarrow$ `JSON File`

## 4. Class Hierarchy
- **User Roles**: `IUser` (Interface) $\rightarrow$ `Administrator`, `BookingAgent`, `Passenger`.
- **Payment Methods**: `IPayment` (Interface) $\rightarrow$ `Cash`, `CreditCard`, `PayPal`.
- **Reports**: `IReport` (Interface) $\rightarrow$ `MaintenanceReport`, `OperationalReport`, `UserActivityReport`.
- **Crew**: `ICrewMember` (Interface) $\rightarrow$ `Pilot`, `FlightAttendant`.
