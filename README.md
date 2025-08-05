Build a Flutter frontend using Clean Architecture with the following tech stack:

- GetX for routing and state management
- Dio for API integration
- Geolocator for getting device location
- GetStorage for local storage of access_token
- Structure using Clean Architecture layers: presentation / domain / data

🧱 Required Screens:
1. Login Screen
   - Input username/password
   - On success, store token using GetStorage
   - Navigate to Clock screen

2. Clock In / Clock Out Screen
   - Fetch current location
   - Compare with office location (lat: 17.9741, lng: 102.6331)
   - If user is within 100 meters, show Clock In/Out buttons
   - On tap, send POST to `/attendance` with:
     {
       type: "in" | "out",
       latitude,
       longitude,
       timestamp (ISO 8601)
     }

3. History Screen
   - GET `/attendance`
   - Show list of logs with time and type

📁 Clean Architecture Structure:
lib/
├── core/
│   └── utils/
├── data/
│   ├── datasources/
│   ├── models/
│   ├── repositories_impl/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── presentation/
│   ├── bindings/
│   ├── controllers/
│   ├── pages/
│   └── widgets/
├── routes/
└── main.dart

Include:
- LocationService abstraction
- AuthRepository and AttendanceRepository
- ApiClient using Dio with interceptor to attach Authorization
