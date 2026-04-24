import 'package:flutter/material.dart';
import '../supabase_service.dart';
import '../models/queue_status.dart';
import 'barge_page.dart';
import 'schedule_page.dart';
import 'queue_page.dart';
import 'account_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedNavIndex = 0;
  QueueStatus? _latestQueueStatus;
  bool _isLoading = true;
  List<dynamic> _allQueueHistory = [];
  List<dynamic> _activeBarge = [];
  Map<String, dynamic>? _peakHourAnalysis;
  String _selectedPortFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadLatestQueueStatus();
    _loadActiveBarge();
    _loadQueueHistory();
    _analyzePeakHours();
  }

  // Load latest queue status
  Future<void> _loadLatestQueueStatus() async {
    try {
      setState(() => _isLoading = true);

      final response = await SupabaseService.client
          .from('queue_status')
          .select()
          .order('created_at', ascending: false)
          .limit(1);

      if (response.isNotEmpty) {
        setState(() {
          _latestQueueStatus = QueueStatus.fromJson(response[0]);
        });
      }
    } catch (e) {
      debugPrint('Error loading queue status: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ===== A. LIVE STATUS INDICATOR - Get status color and label =====
  Map<String, dynamic> _getStatusIndicator(int waitingVehicles) {
    if (waitingVehicles <= 10) {
      return {'color': Colors.green, 'label': 'Light', 'emoji': '🟢'};
    } else if (waitingVehicles <= 20) {
      return {'color': Colors.yellow[700], 'label': 'Moderate', 'emoji': '🟡'};
    } else {
      return {'color': Colors.red, 'label': 'Heavy', 'emoji': '🔴'};
    }
  }

  // ===== B. SMART WAIT TIME CALCULATION - Fetch active barges and calculate =====
  Future<void> _loadActiveBarge() async {
    try {
      final response = await SupabaseService.client
          .from('barge')
          .select()
          .eq('status', 'active');

      setState(() => _activeBarge = response);
    } catch (e) {
      debugPrint('Error loading active barges: $e');
    }
  }

  int _calculateSmartWaitTime(int waitingVehicles) {
    if (_activeBarge.isEmpty) return 0;

    int totalCapacity = 0;
    for (var barge in _activeBarge) {
      totalCapacity += (barge['vehicle_capacity'] as int? ?? 0);
    }

    if (totalCapacity == 0) return 0;
    return ((waitingVehicles / totalCapacity) * 5).toInt();
  }

  // ===== F. QUEUE HISTORY TABLE - Load all queue status records =====
  Future<void> _loadQueueHistory() async {
    try {
      final response = await SupabaseService.client
          .from('queue_status')
          .select()
          .order('created_at', ascending: false);

      setState(() => _allQueueHistory = response);
    } catch (e) {
      debugPrint('Error loading queue history: $e');
    }
  }

  // ===== E. PEAK HOURS ANALYSIS - Find hour with highest waiting_vehicles =====
  Future<void> _analyzePeakHours() async {
    try {
      final response = await SupabaseService.client
          .from('queue_status')
          .select()
          .order('created_at', ascending: false)
          .limit(100);

      if (response.isEmpty) {
        setState(() => _peakHourAnalysis = null);
        return;
      }

      // Group by hour
      Map<int, int> hourlyQueue = {};
      for (var record in response) {
        DateTime createdAt = DateTime.parse(record['created_at']);
        int hour = createdAt.hour;
        int waiting = record['waiting_vehicles'] as int? ?? 0;

        hourlyQueue[hour] = (hourlyQueue[hour] ?? 0) + waiting;
      }

      // Find peak hour
      int peakHour = 0;
      int maxQueue = 0;
      hourlyQueue.forEach((hour, queue) {
        if (queue > maxQueue) {
          maxQueue = queue;
          peakHour = hour;
        }
      });

      setState(() {
        _peakHourAnalysis = {
          'hour': peakHour,
          'maxQueue': maxQueue,
          'hourLabel': '${peakHour.toString().padLeft(2, '0')}:00'
        };
      });
    } catch (e) {
      debugPrint('Error analyzing peak hours: $e');
    }
  }

  // ===== D. ALERT SYSTEM - Generate alerts based on conditions =====
  List<Map<String, dynamic>> _generateAlerts(QueueStatus status) {
    List<Map<String, dynamic>> alerts = [];

    // Alert 1: Queue is too heavy
    if (status.waitingVehicles > 30) {
      alerts.add({
        'type': 'heavy',
        'title': '⚠️ Heavy Queue',
        'message':
            'Waiting vehicles exceed 30 (Current: ${status.waitingVehicles})',
        'color': Colors.red,
      });
    }

    // Alert 2: No active barges
    if (_activeBarge.isEmpty) {
      alerts.add({
        'type': 'critical',
        'title': '🚨 Critical Alert',
        'message': 'No active barges available',
        'color': Colors.red[900],
      });
    }

    // Alert 3: High passenger volume
    if (status.waitingPassengers > 150) {
      alerts.add({
        'type': 'high_passengers',
        'title': '⚠️ High Passenger Volume',
        'message':
            'Waiting passengers exceed 150 (Current: ${status.waitingPassengers})',
        'color': Colors.orange,
      });
    }

    return alerts;
  }

  // ===== G. DECISION SUPPORT - Generate recommendations =====
  String _generateRecommendation(QueueStatus status) {
    if (status.waitingVehicles > 30) {
      return '💡 Suggestion: Activate more barges to handle the heavy queue and reduce wait times.';
    } else if (status.waitingVehicles < 10) {
      return '✓ Queue is manageable. Current operations are efficient.';
    } else if (status.waitingVehicles >= 10 && status.waitingVehicles <= 20) {
      return '💡 Suggestion: Monitor the queue closely. Prepare backup barges if queue continues to grow.';
    }
    return '✓ Operations are running smoothly.';
  }

  // Handle logout
  Future<void> _handleLogout() async {
    try {
      await SupabaseService.signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged out successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // Get page content based on selected navigation
  Widget _getPageContent() {
    try {
      switch (_selectedNavIndex) {
        case 0:
          return _buildDashboardContent();
        case 1:
          return const BargePage();
        case 2:
          return const SchedulePage();
        case 3:
          return const QueuePage();
        case 4:
          return const AccountPage();
        default:
          return _buildDashboardContent();
      }
    } catch (e) {
      debugPrint('Error building page: $e');
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $e'),
            ],
          ),
        ),
      );
    }
  }

  // Build Dashboard Content
  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00294D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SeaQueue Admin Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _handleLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // SECTION 1: LATEST QUEUE STATUS + LIVE INDICATOR
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_latestQueueStatus != null)
            _buildEnhancedQueueStatusCard(_latestQueueStatus!)
          else
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFB74D)),
              ),
              child: const Text(
                'No queue status data available. Please use the Queue Management page to add data.',
              ),
            ),
          const SizedBox(height: 32),

          // SECTION 2: ALERTS SYSTEM
          if (_latestQueueStatus != null &&
              _generateAlerts(_latestQueueStatus!).isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Active Alerts',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00294D),
                  ),
                ),
                const SizedBox(height: 16),
                ..._generateAlerts(_latestQueueStatus!).map((alert) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (alert['color'] as Color).withValues(alpha: 0.1),
                      border: Border.all(color: alert['color'] as Color),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: alert['color'],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert['title'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: alert['color'],
                              ),
                            ),
                            Text(
                              alert['message'],
                              style: TextStyle(
                                fontSize: 12,
                                color: (alert['color'] as Color)
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 32),
              ],
            ),

          // SECTION 3: DECISION SUPPORT
          if (_latestQueueStatus != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF0066CC)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Decision Support',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0066CC),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _generateRecommendation(_latestQueueStatus!),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF00294D),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),

          // SECTION 4: ACTIVE BARGE MONITOR
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Active Barge Monitor',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00294D),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Active: ${_activeBarge.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_activeBarge.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('No active barges available'),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.08),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Barge Name')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Vehicle Capacity')),
                      DataColumn(label: Text('Passenger Capacity')),
                    ],
                    rows: _activeBarge.map((barge) {
                      return DataRow(
                        cells: [
                          DataCell(Text(barge['name'] ?? 'N/A')),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                barge['status'] ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF2E7D32),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          DataCell(Text('${barge['vehicle_capacity'] ?? 0}')),
                          DataCell(Text('${barge['passenger_capacity'] ?? 0}')),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 16),
              // Total capacity summary
              if (_activeBarge.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text(
                            'Total Vehicle Capacity',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFF666666)),
                          ),
                          Text(
                            '${_activeBarge.fold<int>(0, (sum, b) => sum + (b['vehicle_capacity'] as int? ?? 0))}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0066CC),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            'Total Passenger Capacity',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFF666666)),
                          ),
                          Text(
                            '${_activeBarge.fold<int>(0, (sum, b) => sum + (b['passenger_capacity'] as int? ?? 0))}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00BFA5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
            ],
          ),

          // SECTION 5: PEAK HOURS ANALYSIS
          if (_peakHourAnalysis != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Peak Hours Analysis',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00294D),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB74D)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Peak Hour',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFF666666)),
                          ),
                          Text(
                            _peakHourAnalysis!['hourLabel'],
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6F00),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Highest Queue',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFF666666)),
                          ),
                          Text(
                            '${_peakHourAnalysis!['maxQueue']} vehicles',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD32F2F),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),

          // SECTION 6: QUEUE HISTORY TABLE
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Queue History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00294D),
                    ),
                  ),
                  // Port Filter Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedPortFilter,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                            value: 'All', child: Text('All Ports')),
                        DropdownMenuItem(value: 'Sasa', child: Text('Sasa')),
                        DropdownMenuItem(value: 'Samal', child: Text('Samal')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedPortFilter = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_allQueueHistory.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('No queue history available'),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.08),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Port')),
                        DataColumn(label: Text('Waiting Vehicles')),
                        DataColumn(label: Text('Waiting Passengers')),
                        DataColumn(label: Text('Weather')),
                        DataColumn(label: Text('Timestamp')),
                      ],
                      rows: _allQueueHistory
                          .where((record) =>
                              _selectedPortFilter == 'All' ||
                              record['port'] == _selectedPortFilter)
                          .map((record) {
                        DateTime createdAt =
                            DateTime.parse(record['created_at']);
                        return DataRow(
                          cells: [
                            DataCell(Text(record['port'] ?? 'N/A')),
                            DataCell(
                                Text('${record['waiting_vehicles'] ?? 0}')),
                            DataCell(
                                Text('${record['waiting_passengers'] ?? 0}')),
                            DataCell(
                                Text(record['weather_condition'] ?? 'N/A')),
                            DataCell(Text(
                              createdAt.toString().split('.')[0],
                              style: const TextStyle(fontSize: 12),
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ===== ENHANCED QUEUE STATUS CARD WITH LIVE INDICATOR =====
  Widget _buildEnhancedQueueStatusCard(QueueStatus status) {
    final smartWaitTime = _calculateSmartWaitTime(status.waitingVehicles);
    final statusInfo = _getStatusIndicator(status.waitingVehicles);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with timestamp
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Latest Queue Status',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00294D),
                ),
              ),
              Row(
                children: [
                  // FEATURE A: LIVE STATUS INDICATOR
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                          (statusInfo['color'] as Color).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusInfo['color'] as Color),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          statusInfo['emoji'],
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          statusInfo['label'],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: statusInfo['color'],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Updated: ${status.createdAt.toString().split('.')[0]}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF0066CC),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Stats Grid - Enhanced with smart wait time
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Port',
                  value: status.port,
                  icon: Icons.location_on,
                  color: const Color(0xFF0066CC),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Waiting Vehicles',
                  value: '${status.waitingVehicles}',
                  icon: Icons.directions_car,
                  color: const Color(0xFF00BFA5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Waiting Passengers',
                  value: '${status.waitingPassengers}',
                  icon: Icons.people,
                  color: const Color(0xFFFF6F00),
                ),
              ),
              const SizedBox(width: 16),
              // FEATURE B: SMART WAIT TIME (using active barge capacity)
              Expanded(
                child: _buildStatCard(
                  title: 'Smart Est. Wait',
                  value: '${smartWaitTime}m',
                  icon: Icons.schedule,
                  color: const Color(0xFFD32F2F),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  title: 'Active Barges',
                  value: '${_activeBarge.length}',
                  icon: Icons.directions_boat,
                  color: const Color(0xFF6A1B9A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Weather condition
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.cloud,
                  color: Color(0xFF666666),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  'Weather: ${status.weatherCondition}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Stat card builder
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Row(
        children: [
          // Sidebar Navigation
          Container(
            width: 280,
            color: const Color(0xFF00294D),
            child: Column(
              children: [
                // Logo
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0066CC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.directions_boat,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SeaQueue',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Admin Panel',
                              style: TextStyle(
                                color: Color(0xFF0066CC),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  color: Color(0xFF1A3A52),
                  indent: 20,
                  endIndent: 20,
                ),
                const SizedBox(height: 20),
                // Navigation Items
                _buildNavItem(0, Icons.dashboard, 'Dashboard'),
                _buildNavItem(1, Icons.directions_boat, 'Barge Management'),
                _buildNavItem(2, Icons.schedule, 'Schedule'),
                _buildNavItem(3, Icons.queue, 'Queue Status'),
                _buildNavItem(4, Icons.account_circle, 'My Account'),
                const Spacer(),
                // Logout button in sidebar
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _handleLogout,
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD32F2F),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Main Content Area
          Expanded(
            child: _getPageContent(),
          ),
        ],
      ),
    );
  }

  // Navigation item builder
  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedNavIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Material(
        color: isSelected ? const Color(0xFF0066CC) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => setState(() => _selectedNavIndex = index),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
