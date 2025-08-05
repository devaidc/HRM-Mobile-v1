import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/clock_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/slide_to_check_widget.dart';

class ClockPageOld extends GetView<ClockController> {
  const ClockPageOld({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: GestureDetector(
          child: Column(
            children: [
            
              // User Profile and Clock Section (Purple Header)
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF6B46C1), // Purple background
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    // User Profile Section
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          // Profile Picture
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // User Info
                          Expanded(
                            child: Obx(
                              () => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authController.currentUser.value?.username ??
                                        'User',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    authController
                                            .currentUser
                                            .value
                                            ?.company
                                            ?.name ??
                                        'Company',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Logout Button
                          IconButton(
                            onPressed: () =>
                                _showLogoutDialog(context, authController),
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          // Refresh Button
                          IconButton(
                            onPressed: () {
                              controller.checkCurrentClockStatus();
                              Get.snackbar(
                                'Refreshed',
                                'Attendance status updated',
                                snackPosition: SnackPosition.TOP,
                                duration: const Duration(seconds: 1),
                              );
                            },
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Clock IN - Clock OUT Card
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Clock IN - Clock OUT',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Today's Status
                          Obx(
                            () => controller.isTodayComplete.value
                                ? _buildTodayCompleteCard()
                                : _buildClockInOutCard(),
                          ),

                          const SizedBox(height: 16),

                          // Date
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Category Section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Category',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // History Buttons Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildHistoryButton(
                              icon: Icons.history,
                              label: 'History',
                              onTap: () => Get.toNamed('/history'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildHistoryButton(
                              icon: Icons.location_on,
                              label: 'Location',
                              onTap: () => _showLocationInfo(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildHistoryButton(
                              icon: Icons.settings,
                              label: 'Settings',
                              onTap: () => _showSettings(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildHistoryButton(
                              icon: Icons.help,
                              label: 'Help',
                              onTap: () => _showHelp(context),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Location Status Card (if in debug mode)
                      Obx(
                        () => controller.showDebugInfo.value
                            ? _buildLocationStatusCard()
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF2D3748),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home, 'Home', false),
                _buildNavItem(Icons.calendar_today, 'Calendar', true),
                _buildNavItem(Icons.description, 'Documents', false),
                _buildNavItem(Icons.receipt, 'Receipts', false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFF6B46C1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationStatusCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Location Status',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Obx(
            () => controller.currentPosition.value != null
                ? Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            controller.isInOffice.value
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: controller.isInOffice.value
                                ? Colors.green
                                : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.isInOffice.value
                                ? 'In Office Zone'
                                : 'Out of Office Zone',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: controller.isInOffice.value
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Distance: ${controller.distanceToOffice.value.toStringAsFixed(1)}m',
                      ),
                      Text(
                        'Accuracy: ${controller.currentPosition.value!.accuracy.toStringAsFixed(1)}m',
                      ),
                      if (controller.currentLocation != null) ...[
                        Text('Location: ${controller.currentLocation!.name}'),
                        Text(
                          'Threshold: ${controller.currentLocation!.proximityThreshold}m',
                        ),
                      ] else ...[
                        Text('No location set'),
                      ],
                    ],
                  )
                : const Text('Getting location...'),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isActive ? Colors.white : Colors.grey[400], size: 24),
        if (isActive) ...[
          const SizedBox(height: 4),
          Container(
            width: 20,
            height: 2,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  void _showLocationInfo(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Location Information'),
        content: Obx(
          () => controller.currentPosition.value != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latitude: ${controller.currentPosition.value!.latitude.toStringAsFixed(6)}',
                    ),
                    Text(
                      'Longitude: ${controller.currentPosition.value!.longitude.toStringAsFixed(6)}',
                    ),
                    Text(
                      'Accuracy: ${controller.currentPosition.value!.accuracy.toStringAsFixed(1)}m',
                    ),
                    Text(
                      'Distance to Location: ${controller.distanceToOffice.value.toStringAsFixed(1)}m',
                    ),
                    if (controller.currentLocation != null) ...[
                      Text('Location: ${controller.currentLocation!.name}'),
                      Text(
                        'Location Threshold: ${controller.currentLocation!.proximityThreshold}m',
                      ),
                    ] else ...[
                      Text('No location set'),
                    ],
                  ],
                )
              : const Text('No location data available'),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    Get.snackbar(
      'Settings',
      'Settings feature coming soon!',
      snackPosition: SnackPosition.TOP,
    );
  }

  void _showHelp(BuildContext context) {
    Get.snackbar(
      'Help',
      'Help feature coming soon!',
      snackPosition: SnackPosition.TOP,
    );
  }

  void _showLogoutDialog(BuildContext context, AuthController authController) {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              authController.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayCompleteCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[600], size: 24),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Today Complete!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clock In',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        controller.todayClockInTime.value != null
                            ? controller.todayClockInTime.value!
                                  .toString()
                                  .substring(11, 19)
                            : '--:--',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Clock Out',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        controller.todayClockOutTime.value != null
                            ? controller.todayClockOutTime.value!
                                  .toString()
                                  .substring(11, 19)
                            : '--:--',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClockInOutCard() {
    return Column(
      children: [
        // Swipe to Clock Button
        SlideToCheckWidget(
          onCheckIn: controller.clockIn,
          onCheckOut: controller.clockOut,
          isCheckedIn: controller.isCurrentlyClockedIn.value,
          isInZone: controller.isInOffice.value,
        ),

        // Show clock in time if available
        Obx(
          () => controller.todayClockInTime.value != null
              ? Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.login, color: Colors.blue[600], size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Clock In: ',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      Text(
                        controller.todayClockInTime.value!.toString().substring(
                          11,
                          19,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
