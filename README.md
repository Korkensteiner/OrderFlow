# OrderFlow

## Overview

OrderFlow is a cross-platform point-of-sale and order management solution designed for events, festivals, clubs, and temporary food & beverage stands.

The application allows cashiers to create orders, automatically forwards relevant items to the bar or kitchen, and provides real-time sales, revenue, and tip tracking. Multiple devices can connect to the same system and stay synchronized through live updates.

## Key Features

### Point of Sale (POS)

* Fast and intuitive order creation
* Product-based ordering interface
* Automatic total calculation
* Change calculation
* Tip management
* Instant order submission to the bar or kitchen

### Bar & Production View

* Real-time overview of incoming orders
* Live synchronization across devices
* Order status management

Available statuses:

* New
* In Progress
* Later
* Ready
* Served

### Product Management

* Create, edit, and deactivate products
* Manage product categories
* Configure pricing
* Store product costs
* Control which products are forwarded to production stations

### Revenue & Profit Analytics

* Daily sales reports
* Custom date range analysis
* Product and category statistics
* Tip tracking
* Profit calculation based on product costs

### Export & Reporting

* Excel export
* Sales reports
* Revenue analytics
* Automated charts and summaries

---

## Architecture

OrderFlow follows a host-client architecture.

One device acts as the host and provides the central database and API, while additional devices connect through the local network.

```text
┌──────────────────┐
│ POS Terminal     │
│ Host + Database  │
└────────┬─────────┘
         │
         │ Local Network
         │
 ┌───────┴────────┐
 │                │
 ▼                ▼

Bar Device    Admin Device
```

### Supported Platforms

* Windows
* Android
* iOS
* iPadOS
* macOS

---

## Workflow

1. A cashier creates an order.
2. Products are added to the cart.
3. The system calculates the total amount.
4. The customer pays.
5. Change and tips are calculated automatically.
6. The order is saved.
7. Relevant items immediately appear on the bar or kitchen screen.
8. Staff process the order.
9. The order status is updated.
10. The order is served and completed.
11. Revenue and sales data become instantly available for reporting.

---

## Technology Stack

### Frontend

* Flutter

### Backend

* Dart
* Embedded Local API

### Database

* SQLite

### Communication

* REST API
* WebSockets for real-time updates

### Reporting

* Excel exports
* Revenue analytics
* Statistical reporting

---

## Project Goals

* Simple and efficient user experience
* Multi-device support
* Offline-first operation within a local network
* Fast order processing during peak hours
* Transparent revenue and profit tracking
* Cross-platform compatibility

---

## Planned Features

* Role-based access control
* QR-code based device pairing
* Backup and restore functionality
* Multiple production stations (Bar, Kitchen, Grill, etc.)
* Receipt printer integration
* Optional cloud synchronization

---

## Status

OrderFlow is currently under active development and is being designed as a lightweight, reliable, and event-focused POS solution optimized for local network environments.

---

## License

This project is currently in active development and intended for event and club management use cases.
