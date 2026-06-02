# API Integration Flow: From Endpoint to UI

This document explains the complete flow of integrating a new API endpoint into the application, traversing through the Data Layer, Logic Layer, and UI Layer. 

We will build a simple feature: **Fetching a User Profile**.

---

## 1. Flow Overview

The standard architecture flow follows the Clean Architecture principles established in this project:

1. **Service (Data Layer)**: Extends `BaseService`. Responsible for communicating with the network and parsing raw JSON into a Dart model.
2. **Repository (Data Layer)**: Extends `BaseRepository`. Responsible for calling the Service, handling exceptions, and returning a standardized `Either<GFailure, DataModel>` to the Logic layer.
3. **Cubit (Logic Layer)**: Extends `BaseCubit<T>`. Responsible for managing state (`LoadingState`, `SuccessState`, `ErrorState`) based on the Repository's response.
4. **UI Layer**: Uses `BlocBuilder` or `BlocConsumer` to react to the state changes emitted by the Cubit.

---

## 2. Data Model

Before starting, we need a model that extends `BaseModel` (if applicable) or a simple Dart class to hold our data.

```dart
// lib/features/profile/data/models/user_profile_model.dart

class UserProfileModel {
  final String id;
  final String name;
  final String email;

  // Constructor
  UserProfileModel({required this.id, required this.name, required this.email});

  // Factory method to parse JSON into our model
  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}
```

---

## 3. The Service (Remote Data Source)

The Service layer extends `BaseService` and uses its built-in generic methods to execute HTTP requests safely.

```dart
// lib/features/profile/data/services/profile_service.dart

import 'package:tolet/core/base/base_service.dart';
import 'package:tolet/core/networking/api_client.dart'; // Contains HttpMethods
import '../models/user_profile_model.dart';

// 1. Extend BaseService to inherit API handling capabilities
class ProfileService extends BaseService {
  
  // 2. Pass ApiClient to the super constructor
  ProfileService(super.apiClient);

  // 3. Define the method to fetch the profile
  Future<UserProfileModel> getUserProfile() async {
    
    // 4. Use handleDirectApiRequest provided by BaseService
    // This method automatically handles network calls, parsing, and error interception.
    return await handleDirectApiRequest<UserProfileModel>(
      
      // 5. Specify the HTTP method (GET, POST, PUT, DELETE)
      httpMethod: HttpMethods.get, 
      
      // 6. Define the API endpoint route
      endPoint: '/api/v1/profile',
      
      // 7. Provide a callback to convert the raw JSON map into our UserProfileModel
      fromJson: (json) => UserProfileModel.fromJson(json),
    );
  }
}
```

### Detailed Explanation:
- `class ProfileService extends BaseService`: Inheriting `BaseService` gives us access to robust API handlers like `handleDirectApiRequest`.
- `handleDirectApiRequest<UserProfileModel>`: Tells the generic method that we expect a `UserProfileModel` in return. It will throw custom `GException`s if something goes wrong (e.g., 404, 500, network error).
- `fromJson`: A required callback parameter so `BaseService` knows how to parse the JSON `Map` into your specific object type.

---

## 4. The Repository

The Repository bridges the gap between raw data operations and the app's logic. It executes the Service call within a `safeCall` block to convert exceptions into standardized `GFailure` objects.

```dart
// lib/features/profile/data/repositories/profile_repository.dart

import 'package:dartz/dartz.dart';
import 'package:tolet/core/base/base_repository.dart';
import 'package:tolet/core/errors/failures/failures.dart';
import '../models/user_profile_model.dart';
import '../services/profile_service.dart';

// 1. Extend BaseRepository to get access to safeCall
class ProfileRepository extends BaseRepository {
  
  // 2. Inject the Service dependency
  final ProfileService _profileService;
  ProfileRepository(this._profileService);

  // 3. Return Either<GFailure, DataModel> to represent success or failure
  Future<Either<GFailure, UserProfileModel>> getProfile() async {
    
    // 4. Wrap the service execution inside safeCall
    return await safeCall<UserProfileModel>(() async {
      
      // 5. Call the actual service method
      return await _profileService.getUserProfile();
      
    });
  }
}
```

### Detailed Explanation:
- `extends BaseRepository`: We inherit `safeCall`, a helper that runs a function inside a `try-catch` block. It catches `GException`s thrown by `BaseService` and maps them into safe `GFailure` objects.
- `Future<Either<GFailure, UserProfileModel>>`: Returns an `Either` type. `Left` contains the failure (if any), and `Right` contains the actual data.
- `safeCall(...)`: Executes the inner callback. If it works, it wraps the data in `Right(data)`. If it fails, it maps the error and returns `Left(GFailure)`.

---

## 5. The Cubit (Logic Layer)

The Cubit manages the state for the UI. Since we are using `BaseCubit`, we don't need to manually create Initial, Loading, Success, and Error states every time.

```dart
// lib/features/profile/logic/cubit/profile_cubit.dart

import 'package:tolet/core/base/base_cubit.dart';
import '../data/repositories/profile_repository.dart';
import '../data/models/user_profile_model.dart';

// 1. Extend BaseCubit and define the type of data we expect on Success (UserProfileModel)
class ProfileCubit extends BaseCubit<UserProfileModel> {
  
  // 2. Inject the Repository
  final ProfileRepository _repository;
  ProfileCubit(this._repository);

  // 3. Define the action method called by the UI
  Future<void> fetchProfile() async {
    
    // 4. Emit LoadingState so the UI can show a spinner
    emitLoading();

    // 5. Await the repository result
    final result = await _repository.getProfile();

    // 6. Handle the Either result using fold()
    result.fold(
      // 7. If Left (Failure): Emit ErrorState with the failure message
      (failure) => emitError(failure.message),
      
      // 8. If Right (Success): Emit SuccessState with the returned profile data
      (profileData) => emitSuccess(profileData),
    );
  }
}
```

### Detailed Explanation:
- `extends BaseCubit<UserProfileModel>`: We specify that this Cubit handles `UserProfileModel`. This makes `SuccessState` strongly typed (`SuccessState<UserProfileModel>`).
- `emitLoading()`: A helper method from `BaseCubit` that emits `LoadingState()`.
- `result.fold(left, right)`: This is how we unwrap the `Either` result from the repository.
- `emitError()` / `emitSuccess()`: Helper methods from `BaseCubit` that emit `ErrorState` and `SuccessState` respectively.

---

## 6. The UI Layer

Finally, we connect our Cubit to the UI using Flutter Bloc's `BlocProvider` and `BlocBuilder`.

```dart
// lib/features/profile/ui/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tolet/core/base/base_cubit.dart'; // Base states are defined here
import '../logic/cubit/profile_cubit.dart';
import '../data/models/user_profile_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      
      // 1. Listen to the ProfileCubit state changes
      body: BlocBuilder<ProfileCubit, BaseState>(
        builder: (context, state) {
          
          // 2. Handle Loading State
          if (state is LoadingState) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          // 3. Handle Error State
          else if (state is ErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message, style: const TextStyle(color: Colors.red)),
                  ElevatedButton(
                    onPressed: () => context.read<ProfileCubit>().fetchProfile(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } 
          
          // 4. Handle Success State
          // Notice we explicitly cast state to SuccessState<UserProfileModel>
          else if (state is SuccessState<UserProfileModel>) {
            final user = state.data;
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ID: ${user.id}', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('Name: ${user.name}', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('Email: ${user.email}', style: const TextStyle(fontSize: 18)),
                ],
              ),
            );
          }
          
          // 5. Handle Initial State or unknown states
          return const Center(child: Text('Press button to load profile.'));
        },
      ),
      
      // A button to trigger the API call
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Trigger the fetchProfile method in our Cubit
          context.read<ProfileCubit>().fetchProfile();
        },
        child: const Icon(Icons.download),
      ),
    );
  }
}
```

### Detailed Explanation:
- `BlocBuilder<ProfileCubit, BaseState>`: The builder listens to state changes emitted by `ProfileCubit`.
- `state is LoadingState`: Checks if `emitLoading()` was called. Shows a spinner.
- `state is ErrorState`: Checks if `emitError()` was called. Extracts `state.message` to show the error.
- `state is SuccessState<UserProfileModel>`: Checks if `emitSuccess()` was called. Since it is strongly typed, we can access the data using `state.data` which is guaranteed to be a `UserProfileModel`.

---

## Summary of the Integration Flow

1. **User interaction** happens in the UI (`floatingActionButton.onPressed`).
2. UI calls **Cubit method** (`context.read<ProfileCubit>().fetchProfile()`).
3. Cubit emits **`LoadingState`** (UI updates to show spinner).
4. Cubit calls **Repository method** (`_repository.getProfile()`).
5. Repository executes **Service method** inside `safeCall` (`_profileService.getUserProfile()`).
6. Service calls network using `handleDirectApiRequest` and parses JSON via `fromJson`.
7. Service returns data Model.
8. Repository wraps data Model in **`Right(data)`** and returns it to Cubit.
9. Cubit processes the result and emits **`SuccessState<Model>`**.
10. UI **BlocBuilder** updates to show the actual data (`state.data`).
