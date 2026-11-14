# User Guide

This guide provides step-by-step instructions on how to use the Airline Reservation and Management System based on your assigned role.

## 1. General Access
When you start the application, you will see the **Main Menu**.
- **Login**: Enter your username and password to access your role-specific dashboard.
- **Sign Up**: Create a new account as a Passenger or a Booking Agent.

## 2. Passenger Workflow
Once logged in as a Passenger, you can:
- **Search Flights**: Enter origin and destination to find available flights.
- **Book a Flight**:
    1. Select a flight from the search results.
    2. View the seat map and choose an available seat (Economy/Business/First).
    3. Select a payment method (Cash, Credit Card, or PayPal).
- **Manage Reservations**: View your current bookings or cancel an existing one.
- **Check-In**: Use the check-in feature to confirm your attendance for an upcoming flight.

## 3. Booking Agent Workflow
Booking Agents facilitate travel for others:
- **Proxy Booking**: Perform the same booking process as a passenger, but associate the reservation with a specific Passenger ID.
- **Reservation Edits**: Modify seat assignments or cancel bookings on behalf of passengers.

## 4. Administrator Workflow
Administrators manage the airline's infrastructure:
- **Fleet Management**: Add new aircraft and define their total seat capacity.
- **Flight Scheduling**: Create flights, assign them to aircraft, and set departure/arrival times.
- **Crew Assignment**: Assign a Pilot and a Flight Attendant to a flight.
- **Operational Control**: Update a flight's status (e.g., change "Scheduled" to "Delayed").
- **Reporting**: Generate monthly reports for operations, maintenance, and user activity.

## 5. Troubleshooting
- **"Invalid choice"**: You entered a number not listed in the current menu.
- **"Login failed"**: Either the username does not exist or the password was incorrect.
- **Data Persistence**: Ensure the `data/` folder is present in the root directory; otherwise, the system cannot save or load your bookings.
