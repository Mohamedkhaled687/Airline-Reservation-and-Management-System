# Feature Breakdown

This document provides a detailed breakdown of the features implemented in the Airline Reservation and Management System, categorized by user role.

## Administrator Features
The Administrator has full control over the airline's operational assets and system reporting.

| Feature | Description |
|---|---|
| **Flight Management** | Create new flights, update flight details, change flight status, and manage flight schedules. |
| **Aircraft Management** | Add new aircraft to the fleet and manage seat distributions. |
| **Crew Management** | Assign qualified Pilots and Flight Attendants to specific flights. |
| **Maintenance Logs** | Record maintenance activities for aircraft to track fleet health. |
| **Reporting Engine** | Generate monthly reports for operations, maintenance, and user activity. |
| **User Administration** | Manage system users and roles. |

## Booking Agent Features
Booking Agents act as intermediaries, facilitating the travel process for passengers.

| Feature | Description |
|---|---|
| **Flight Search** | Search for available flights based on criteria (origin, destination, date). |
| **Proxy Booking** | Create reservations on behalf of passengers. |
| **Reservation Management** | Modify or cancel reservations made by passengers. |

## Passenger Features
Passengers interact with the system to manage their own travel.

| Feature | Description |
|---|---|
| **Account Management** | Sign up and manage a personal profile. |
| **Flight Search** | Find flights that match their travel needs. |
| **Self-Service Booking** | Book flights and select preferred seats. |
| **My Reservations** | View a list of all current and past reservations. |
| **Reservation Edits** | Modify seat selection or cancel a booking. |
| **Digital Check-In** | Complete the check-in process prior to flight departure. |

## Core System Features
Cross-cutting functionality that supports all roles.

- **Authentication System**: Secure login and logout mechanism.
- **Payment Gateway**: Abstracted payment processing supporting Cash, Credit Card, and PayPal.
- **JSON Persistence**: Automatic saving and loading of all entities from the `data/` directory.
- **Input Validation**: Structured prompts to ensure data integrity during interactive entries.
