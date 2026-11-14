# Project Scope

This document defines the boundaries of the Airline Reservation and Management System.

## In-Scope
The following features and capabilities are fully implemented and supported by the system:

### 1. Core Domain Entities
- **Aircraft**: Model and seat configuration management.
- **Flight**: Scheduling, status tracking, and crew assignment.
- **Reservation**: Linking passengers to specific flights and seats.
- **User**: Role-based profiles (Admin, Agent, Passenger).

### 2. Key Workflows
- **The Booking Lifecycle**: Search $\rightarrow$ Seat Selection $\rightarrow$ Payment $\rightarrow$ Reservation.
- **The Operation Lifecycle**: Aircraft Provisioning $\rightarrow$ Flight Scheduling $\rightarrow$ Crew Assignment $\rightarrow$ Flight Completion.
- **The Maintenance Lifecycle**: Incident/Scheduled Maintenance $\rightarrow$ Logging $\rightarrow$ Reporting.
- **The Passenger Lifecycle**: Sign-up $\rightarrow$ Booking $\rightarrow$ Check-in.

### 3. Technical Implementations
- **Persistence**: JSON-based file storage for all entities.
- **Security**: Password hashing and RBAC.
- **Payment**: Support for multiple simulated payment strategies.
- **Reporting**: Text-based report generation for administrators.

## Out-of-Scope
The following items are explicitly not part of the current implementation:

### 1. Real-time Integration
- **Live API Integrations**: No connection to real-world airline APIs, GDS (Global Distribution Systems), or real payment processors.
- **Real-time Notifications**: No email or SMS alerts for flight delays or booking confirmations.

### 2. Advanced Scheduling
- **Automatic Crew Scheduling**: Crew assignment is manual (by Admin); there is no automated scheduling algorithm to optimize crew rotations.
- **Dynamic Pricing**: Ticket prices are not dynamic; there is no implementation of revenue management or surge pricing.

### 3. User Interface
- **GUI/Web Interface**: The system is strictly a console-based application. There is no web portal or mobile app.
- **Interactive Seat Maps**: Seat selection is text-based rather than a visual grid.

### 4. Regulatory & Legal
- **Passport/Visa Validation**: The system does not verify travel documents or regulatory requirements for international travel.
- **Tax Calculation**: Tax and fees are not calculated separately from the ticket price.
