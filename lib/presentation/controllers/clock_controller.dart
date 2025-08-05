import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/usecases/clock_in_usecase.dart';
import '../../domain/usecases/clock_out_usecase.dart';
import '../../core/utils/location_service.dart';
import '../../core/utils/api_client.dart';
import '../../domain/entities/location.dart';

class ClockController extends GetxController {
  final ClockInUseCase clockInUseCase;
  final ClockOutUseCase clockOutUseCase;
  final LocationService locationService;

  ClockController(this.clockInUseCase, this.clockOutUseCase, this.locationService);

  // User location management (following new workflow)
  final userLocations = <Location>[].obs;
  Location? _currentLocation;

  // Getters for current location
  Location? get currentLocation => _currentLocation;
  double get currentLocationLatitude => _currentLocation?.latitude ?? 0.0;
  double get currentLocationLongitude => _currentLocation?.longitude ?? 0.0;
  double get currentLocationThreshold => _currentLocation?.proximityThreshold ?? 100.0;

  final isLoading = false.obs;
  final isInOffice = false.obs;
  final currentPosition = Rxn<Position>();
  final distanceToOffice = 0.0.obs;
  final errorMessage = ''.obs;
  final isClockingIn = false.obs;
  final isClockingOut = false.obs;
  final showDebugInfo = false.obs;
  final isCurrentlyClockedIn = false.obs; // Track if user is currently clocked in
  final isTodayComplete = false.obs; // Track if today's attendance is complete
  final todayClockInTime = Rxn<DateTime>(); // Store today's clock in time
  final todayClockOutTime = Rxn<DateTime>(); // Store today's clock out time

  @override
  void onInit() {
    super.onInit();
    checkLocationPermission();
    checkCurrentClockStatus();
  }

  Future<void> checkLocationPermission() async {
    try {
      LocationPermission permission = await locationService.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await locationService.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        errorMessage.value = 'Location permission is required';
        return;
      }

      await getCurrentLocation();
      startLocationTracking();
    } catch (e) {
      errorMessage.value = 'Error checking location permission: $e';
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      errorMessage.value = 'Getting your location...';
      
      final position = await locationService.getCurrentLocation();
      currentPosition.value = position;
      calculateDistanceToOffice();
      
      // Clear error message if successful
      if (errorMessage.value == 'Getting your location...') {
        errorMessage.value = '';
      }
      
      print('Location obtained: ${position.latitude}, ${position.longitude} (accuracy: ${position.accuracy}m)');
    } catch (e) {
      errorMessage.value = 'Error getting location: $e';
      print('Location error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void startLocationTracking() {
    locationService.getPositionStream().listen(
      (position) {
        // Only update if we have a better position (higher accuracy or significantly different)
        if (currentPosition.value == null || 
            position.accuracy < currentPosition.value!.accuracy ||
            _calculateDistanceBetweenPositions(currentPosition.value!, position) > 10) {
          
          currentPosition.value = position;
          calculateDistanceToOffice();
          
          print('Location updated: ${position.latitude}, ${position.longitude} (accuracy: ${position.accuracy}m)');
        }
      },
      onError: (error) {
        errorMessage.value = 'Location tracking error: $error';
        print('Location tracking error: $error');
      },
    );
  }

  double _calculateDistanceBetweenPositions(Position pos1, Position pos2) {
    return locationService.calculateDistance(
      pos1.latitude, pos1.longitude,
      pos2.latitude, pos2.longitude,
    );
  }

  Future<void> refreshLocation() async {
    await getCurrentLocation();
  }

  void toggleDebugInfo() {
    showDebugInfo.value = !showDebugInfo.value;
  }

  // Test distance calculation with known coordinates
  void testDistanceCalculation() {
    print('=== Testing Distance Calculation ===');
    
    // Test 1: Same location (should be 0m)
    final testDistance1 = locationService.calculateDistance(
      17.9741, 102.6331, // Test location
      17.9741, 102.6331, // Same location
    );
    print('Test 1 - Same location: ${testDistance1.toStringAsFixed(2)}m (expected: 0.00m)');
    
    // Test 2: Very close location (should be small distance)
    final testDistance2 = locationService.calculateDistance(
      17.9741, 102.6331, // Test location
      17.9742, 102.6331, // 0.0001 degree difference (roughly 11m)
    );
    print('Test 2 - Close location: ${testDistance2.toStringAsFixed(2)}m (expected: ~11m)');
    
    // Test 3: 100m away (should be around 100m)
    final testDistance3 = locationService.calculateDistance(
      17.9741, 102.6331, // Test location
      17.9751, 102.6331, // 0.001 degree difference (roughly 111m)
    );
    print('Test 3 - 100m away: ${testDistance3.toStringAsFixed(2)}m (expected: ~111m)');
    
    print('====================================');
  }

  void calculateDistanceToOffice() {
    if (currentPosition.value != null && _currentLocation != null) {
      final currentLat = currentPosition.value!.latitude;
      final currentLon = currentPosition.value!.longitude;
      
      // Debug logging
      print('=== Distance Calculation Debug ===');
      print('Current Position: $currentLat, $currentLon');
      print('Current Location: ${_currentLocation!.latitude}, ${_currentLocation!.longitude}');
      
      final distance = locationService.calculateDistance(
        currentLat,
        currentLon,
        _currentLocation!.latitude,
        _currentLocation!.longitude,
      );
      
      print('Calculated Distance: ${distance.toStringAsFixed(2)}m');
      print('Proximity Threshold: ${_currentLocation!.proximityThreshold}m');
      print('Is In Office: ${distance <= _currentLocation!.proximityThreshold}');
      print('================================');
      
      distanceToOffice.value = distance;
      isInOffice.value = distance <= _currentLocation!.proximityThreshold;
    } else {
      // No current location set, default to not in office
      isInOffice.value = false;
      distanceToOffice.value = 0.0;
    }
  }

  void setCurrentLocationToPosition() {
    if (currentPosition.value != null) {
      // Create a temporary location for current position
      _currentLocation = Location(
        id: 'temp',
        name: 'Current Position',
        latitude: currentPosition.value!.latitude,
        longitude: currentPosition.value!.longitude,
        proximityThreshold: 100.0,
        isActive: true,
        userId: 'current',
      );
      calculateDistanceToOffice();
      
      Get.snackbar(
        'Location Updated',
        'Location set to your current position: ${_currentLocation!.latitude.toStringAsFixed(6)}, ${_currentLocation!.longitude.toStringAsFixed(6)}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void clearCurrentLocation() {
    _currentLocation = null;
    calculateDistanceToOffice();
    
    Get.snackbar(
      'Location Cleared',
      'Current location has been cleared',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  // Check if user is currently clocked in by looking at today's attendance
  Future<void> checkCurrentClockStatus() async {
    try {
      print('Following workflow: Check current clock status');
      print('Step 1: Get today\'s attendance records...');
      
      // Step 1: Get today's attendance following workflow
      final response = await ApiClient().dio.get('/attendance/today');
      final List<dynamic> attendanceRecords = response.data;
      
      print('Today\'s attendance records: $attendanceRecords');
      
      // Step 2: Check if there's a clock in without a corresponding clock out
      bool hasClockIn = false;
      bool hasClockOut = false;
      DateTime? clockInTime;
      DateTime? clockOutTime;
      
      for (final record in attendanceRecords) {
        final timestamp = DateTime.parse(record['timestamp']);
        if (record['type'] == 'in') {
          hasClockIn = true;
          clockInTime = timestamp;
        } else if (record['type'] == 'out') {
          hasClockOut = true;
          clockOutTime = timestamp;
        }
      }
      
      // Step 3: Set clock status based on workflow logic
      // If there's a clock in but no clock out, user is currently clocked in
      isCurrentlyClockedIn.value = hasClockIn && !hasClockOut;
      
      // If there's both clock in and clock out, today is complete
      isTodayComplete.value = hasClockIn && hasClockOut;
      
      // Store the times
      todayClockInTime.value = clockInTime;
      todayClockOutTime.value = clockOutTime;
      
      print('Clock status: ${isCurrentlyClockedIn.value ? 'Clocked In' : 'Not Clocked In'}');
      print('Today complete: ${isTodayComplete.value ? 'Yes' : 'No'}');
      if (clockInTime != null) {
        print('Clock in time: ${clockInTime.toString().substring(11, 19)}');
      }
      if (clockOutTime != null) {
        print('Clock out time: ${clockOutTime.toString().substring(11, 19)}');
      }
      
    } catch (e) {
      print('Error checking clock status: $e');
      // Default to not clocked in on error
      isCurrentlyClockedIn.value = false;
      isTodayComplete.value = false;
    }
  }

  Future<void> clockIn() async {
    if (currentPosition.value == null) {
      errorMessage.value = 'Location not available. Please wait for GPS signal.';
      Get.snackbar(
        'Location Error',
        'Location not available. Please wait for GPS signal.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if today is already complete
    if (isTodayComplete.value) {
      Get.snackbar(
        'Today Complete',
        'You have already completed today\'s attendance',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if already clocked in
    if (isCurrentlyClockedIn.value) {
      Get.snackbar(
        'Already Clocked In',
        'You are already clocked in for today',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if outside office area and show confirmation
    if (!isInOffice.value) {
      final shouldProceed = await _showOutsideAreaConfirmation('Clock In');
      if (!shouldProceed) {
        return;
      }
    }

    try {
      isClockingIn.value = true;
      errorMessage.value = '';
      
      print('Starting clock in process...');
      print('Current position: ${currentPosition.value!.latitude}, ${currentPosition.value!.longitude}');
      print('Distance to office: ${distanceToOffice.value}m');
      
      final attendance = await clockInUseCase.execute(
        currentPosition.value!.latitude,
        currentPosition.value!.longitude,
      );
      
      print('Clock in successful: ${attendance.id}');
      
      // Set the clocked in state and store the time
      isCurrentlyClockedIn.value = true;
      todayClockInTime.value = attendance.timestamp;
      
      Get.snackbar(
        '✅ Clock In Successful',
        'Clocked in at ${attendance.timestamp.toString().substring(11, 19)}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      
      // Clear any previous errors
      errorMessage.value = '';
      
    } catch (e) {
      print('Clock in error: $e');
      errorMessage.value = 'Clock in failed: $e';
      
      Get.snackbar(
        '❌ Clock In Failed',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.error, color: Colors.white),
      );
    } finally {
      isClockingIn.value = false;
    }
  }

  Future<void> clockOut() async {
    if (currentPosition.value == null) {
      errorMessage.value = 'Location not available. Please wait for GPS signal.';
      Get.snackbar(
        'Location Error',
        'Location not available. Please wait for GPS signal.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if today is already complete
    if (isTodayComplete.value) {
      Get.snackbar(
        'Today Complete',
        'You have already completed today\'s attendance',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if not clocked in
    if (!isCurrentlyClockedIn.value) {
      Get.snackbar(
        'Not Clocked In',
        'You need to clock in first before clocking out',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if outside office area and show confirmation
    if (!isInOffice.value) {
      final shouldProceed = await _showOutsideAreaConfirmation('Clock Out');
      if (!shouldProceed) {
        return;
      }
    }

    try {
      isClockingOut.value = true;
      errorMessage.value = '';
      
      print('Starting clock out process...');
      print('Current position: ${currentPosition.value!.latitude}, ${currentPosition.value!.longitude}');
      
      final attendance = await clockOutUseCase.execute(
        currentPosition.value!.latitude,
        currentPosition.value!.longitude,
      );
      
      print('Clock out successful: ${attendance.id}');
      
      // Reset the clocked in state and mark today as complete
      isCurrentlyClockedIn.value = false;
      isTodayComplete.value = true;
      todayClockOutTime.value = attendance.timestamp;
      
      Get.snackbar(
        '✅ Clock Out Successful',
        'Clocked out at ${attendance.timestamp.toString().substring(11, 19)}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      
      // Clear any previous errors
      errorMessage.value = '';
      
    } catch (e) {
      print('Clock out error: $e');
      errorMessage.value = 'Clock out failed: $e';
      
      Get.snackbar(
        '❌ Clock Out Failed',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.error, color: Colors.white),
      );
    } finally {
      isClockingOut.value = false;
    }
  }

  Future<bool> _showOutsideAreaConfirmation(String action) async {
    return await Get.dialog<bool>(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.location_off,
              color: Colors.orange[600],
              size: 24,
            ),
            const SizedBox(width: 8),
            const Text('Outside Office Area'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are currently outside the designated office area.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
            // const SizedBox(height: 8),
            // Text(
            //   'Distance to office: ${distanceToOffice.value.toStringAsFixed(1)}m',
            //   style: TextStyle(
            //     fontSize: 14,
            //     color: Colors.grey[600],
            //     fontWeight: FontWeight.w500,
            //   ),
            // ),
            const SizedBox(height: 12),
            Text(
              'Are you sure you want to $action?',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text('Yes, $action'),
          ),
        ],
      ),
    ) ?? false;
  }
} 