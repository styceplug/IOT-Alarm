import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/alarm_controller.dart';
import '../../../models/app_models.dart';


class AlarmHistoryScreen extends StatelessWidget {
  const AlarmHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AlarmController>();

    return Scaffold(
      backgroundColor: Colors.grey[100], // Adjust to AppColors
      appBar: AppBar(
        title: const Text('Alert History'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () {
              // Confirm dialog
              Get.defaultDialog(
                  title: "Clear History",
                  middleText: "Are you sure you want to delete all history?",
                  textConfirm: "Delete",
                  textCancel: "Cancel",
                  confirmTextColor: Colors.white,
                  onConfirm: () {
                    controller.clearHistory();
                    Get.back();
                  }
              );
            },
          )
        ],
      ),
      body: Obx(() {
        if (controller.alertHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 60, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  "No alerts recorded yet",
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.alertHistory.length,
          itemBuilder: (context, index) {
            final alert = controller.alertHistory[index];
            return _buildAlertCard(alert);
          },
        );
      }),
    );
  }

  Widget _buildAlertCard(AlertHistoryModel alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title and Time
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded, color: Colors.red),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        alert.timeAgo,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  alert.timeAgo,
                  style: TextStyle(color: Colors.grey[500], fontSize: 10),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              alert.body,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),

          // Image Preview (If exists)
          if (alert.imageUrl != null && alert.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  alert.imageUrl!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 100,
                      color: Colors.grey[200],
                      alignment: Alignment.center,
                      child: const Text('Image unavailable'),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}