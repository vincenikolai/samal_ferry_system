import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/queue_status.dart';

class QueuePage extends StatefulWidget {
  const QueuePage({Key? key}) : super(key: key);

  @override
  State<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends State<QueuePage> {
  final DataService _dataService = DataService();
  final TextEditingController _vehiclesController = TextEditingController();
  final TextEditingController _passengersController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _selectedPort = 'Sasa';
  String _selectedWeather = 'Clear';
  bool _isSubmitting = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Load queue history when page initializes
    _dataService.loadQueueStatus(limit: 50);
  }

  // Handle form submission
  Future<void> _submitQueueUpdate() async {
    // Validate inputs
    if (_vehiclesController.text.isEmpty ||
        _passengersController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Please fill all fields')),
      );
      return;
    }

    // Validate numbers
    try {
      int vehicles = int.parse(_vehiclesController.text);
      int passengers = int.parse(_passengersController.text);

      if (vehicles < 0 || passengers < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Values must be non-negative')),
        );
        return;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Please enter valid numbers')),
      );
      return;
    }

    try {
      setState(() => _isSubmitting = true);

      // Create queue status record
      final queueStatus = QueueStatus(
        id: DateTime.now().toString(),
        createdAt: DateTime.now(),
        port: _selectedPort,
        waitingVehicles: int.parse(_vehiclesController.text),
        waitingPassengers: int.parse(_passengersController.text),
        weatherCondition: _selectedWeather,
      );

      // Create through DataService
      await _dataService.createQueueStatus(queueStatus);

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Queue status updated successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Clear form
        _vehiclesController.clear();
        _passengersController.clear();
        setState(() {
          _selectedPort = 'Sasa';
          _selectedWeather = 'Clear';
          _searchQuery = '';
        });
        _searchController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _vehiclesController.dispose();
    _passengersController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<QueueStatus>>(
      stream: _dataService.queueStatusStream,
      builder: (context, snapshot) {
        final allQueue = snapshot.data ?? [];
        final filteredQueue = _dataService.searchQueueStatus(_searchQuery);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Title
              const Text(
                'Queue Management',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Two column layout
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Queue Update Form (Left Column)
                  Expanded(
                    flex: 1,
                    child: _buildQueueForm(),
                  ),
                  const SizedBox(width: 32),

                  // Recent Queue History (Right Column)
                  Expanded(
                    flex: 1,
                    child: _buildQueueHistory(filteredQueue, allQueue.length),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Build Queue Update Form
  Widget _buildQueueForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Update Queue Status',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Port Selection
          const Text(
            'Port',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedPort,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: ['Sasa', 'Samal']
                .map((port) => DropdownMenuItem(
                      value: port,
                      child: Text(port),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedPort = value ?? 'Sasa';
              });
            },
          ),
          const SizedBox(height: 20),

          // Waiting Vehicles
          const Text(
            'Waiting Vehicles',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _vehiclesController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'e.g., 15',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Waiting Passengers
          const Text(
            'Waiting Passengers',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passengersController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'e.g., 250',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Weather Condition
          const Text(
            'Weather Condition',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedWeather,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: ['Clear', 'Cloudy', 'Rainy', 'Stormy']
                .map((weather) => DropdownMenuItem(
                      value: weather,
                      child: Text(weather),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedWeather = value ?? 'Clear';
              });
            },
          ),
          const SizedBox(height: 32),

          // Submit Button
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitQueueUpdate,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Submit Queue Update'),
          ),
        ],
      ),
    );
  }

  // Build Recent Queue History
  Widget _buildQueueHistory(List<QueueStatus> filteredQueue, int totalCount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Queue Updates',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Showing ${filteredQueue.length} of $totalCount updates',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _dataService.loadQueueStatus(limit: 50),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search Bar for filtering
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
            decoration: InputDecoration(
              hintText: 'Search by port (Sasa, Samal)...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (filteredQueue.isEmpty && totalCount == 0)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFB74D)),
              ),
              child: const Center(
                child: Text('No queue updates found'),
              ),
            )
          else if (filteredQueue.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E5F5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBA68C8)),
              ),
              child: Center(
                child: Text('No results for "$_searchQuery"'),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredQueue.length,
              itemBuilder: (context, index) {
                final queue = filteredQueue[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            queue.port,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                queue.createdAt.toString().split('.')[0],
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  _dataService.deleteQueueStatus(queue.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('✅ Record deleted'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                },
                                child: const Icon(Icons.delete,
                                    size: 16, color: Colors.red),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('🚗 Vehicles: ${queue.waitingVehicles}'),
                      Text('👥 Passengers: ${queue.waitingPassengers}'),
                      Text('🌤️ Weather: ${queue.weatherCondition}'),
                      const SizedBox(height: 8),
                      Text(
                        '⏱️ Est. Wait: ${queue.getEstimatedWaitTime()} min',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
