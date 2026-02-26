# Coffee App - Clean Architecture

A Flutter application built with Clean Architecture principles.

## Project Structure

```
lib/
├── core/                      # Shared infrastructure
│   ├── di/                    # Dependency injection (GetIt)
│   ├── network/               # HTTP client (Dio)
│   ├── database/              # Local storage (SQLite)
│   ├── constants/             # App-wide constants
│   └── errors/                # Failure handling
├── data/                      # External data layer
│   ├── models/                # DTOs & JSON serialization
│   ├── datasources/
│   │   ├── remote/            # API calls
│   │   └── local/             # Database operations
│   └── repositories/          # Repository implementations
├── domain/                    # Business logic layer
│   ├── entities/              # Business objects
│   ├── repositories/          # Repository contracts
│   └── usecases/              # Use cases
└── presentation/              # UI layer
    ├── blocs/                 # BLoC state management
    ├── cubits/                # Cubit state management
    ├── pages/                 # Screens
    └── widgets/               # Reusable components
```

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_bloc | ^8.1.3 | State management |
| get_it | ^7.6.0 | Dependency injection |
| dartz | ^0.10.1 | Functional programming |
| equatable | ^2.0.5 | Value equality |
| dio | ^5.3.3 | HTTP client |
| sqflite | ^2.3.0 | Local database |
| cached_network_image | ^3.3.0 | Image caching |

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

## Architecture Overview

This project follows **Clean Architecture** with three main layers:

- **Domain Layer** - Business logic, entities, and repository contracts
- **Data Layer** - API/database implementation and data models
- **Presentation Layer** - UI components and state management

The **Core** folder contains shared utilities and infrastructure code.

## Development

Each folder contains placeholder files with TODO comments to guide implementation.
