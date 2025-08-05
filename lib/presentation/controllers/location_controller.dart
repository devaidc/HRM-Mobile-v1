import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/location.dart';
import '../../domain/usecases/get_user_locations_usecase.dart';
import '../../domain/usecases/create_location_usecase.dart';

class LocationController extends GetxController {
  final GetUserLocationsUseCase getUserLocationsUseCase;
  final CreateLocationUseCase createLocationUseCase;

  LocationController(this.getUserLocationsUseCase, this.createLocationUseCase);

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final locations = <Location>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadUserLocations();
  }

  Future<void> loadUserLocations() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      print('Loading user locations...');
      final userLocations = await getUserLocationsUseCase.execute();
      locations.value = userLocations;
      print('Loaded ${userLocations.length} locations');
      
    } catch (e) {
      print('Load locations error: $e');
      errorMessage.value = 'Failed to load locations: $e';
      
      Get.snackbar(
        '❌ Location Error',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createLocation(String name, double latitude, double longitude, double proximityThreshold) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      print('Creating location: $name');
      final newLocation = await createLocationUseCase.execute(name, latitude, longitude, proximityThreshold);
      
      // Add to the list
      locations.add(newLocation);
      
      Get.snackbar(
        '✅ Location Created',
        'Location "$name" created successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      
    } catch (e) {
      print('Create location error: $e');
      errorMessage.value = 'Failed to create location: $e';
      
      Get.snackbar(
        '❌ Create Location Failed',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void refreshLocations() {
    loadUserLocations();
  }
} 