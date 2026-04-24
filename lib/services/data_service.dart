import 'dart:async';
import 'package:flutter/material.dart';
import '../supabase_service.dart';
import '../models/barge.dart';
import '../models/queue_status.dart';
import '../models/schedule.dart';

class DataService {
  // Singleton pattern
  static final DataService _instance = DataService._internal();

  factory DataService() {
    return _instance;
  }

  DataService._internal();

  // StreamControllers for real-time updates
  final StreamController<List<Barge>> _bargesController =
      StreamController<List<Barge>>.broadcast();
  final StreamController<List<QueueStatus>> _queueStatusController =
      StreamController<List<QueueStatus>>.broadcast();
  final StreamController<List<Schedule>> _schedulesController =
      StreamController<List<Schedule>>.broadcast();

  // Expose streams
  Stream<List<Barge>> get bargesStream => _bargesController.stream;
  Stream<List<QueueStatus>> get queueStatusStream =>
      _queueStatusController.stream;
  Stream<List<Schedule>> get schedulesStream => _schedulesController.stream;

  // Local cache
  List<Barge> _bargesCache = [];
  List<QueueStatus> _queueStatusCache = [];
  List<Schedule> _schedulesCache = [];

  // =====================================================
  // BARGE OPERATIONS
  // =====================================================

  Future<void> loadBarges() async {
    try {
      final response =
          await SupabaseService.client.from('barge').select().order('name');
      _bargesCache =
          (response as List).map((item) => Barge.fromJson(item)).toList();
      _bargesController.add(_bargesCache);
      debugPrint('✅ Barges loaded: ${_bargesCache.length}');
    } catch (e) {
      debugPrint('❌ Error loading barges: $e');
      _bargesController.addError(e);
    }
  }

  Future<Barge?> createBarge(Barge barge) async {
    try {
      final response = await SupabaseService.client
          .from('barge')
          .insert(barge.toJson())
          .select()
          .single();

      final newBarge = Barge.fromJson(response);
      _bargesCache.add(newBarge);
      _bargesCache.sort((a, b) => a.name.compareTo(b.name));
      _bargesController.add(_bargesCache);

      debugPrint('✅ Barge created: ${newBarge.name}');
      return newBarge;
    } catch (e) {
      debugPrint('❌ Error creating barge: $e');
      rethrow;
    }
  }

  Future<Barge?> updateBarge(String id, Barge barge) async {
    try {
      final response = await SupabaseService.client
          .from('barge')
          .update(barge.toJson())
          .eq('id', id)
          .select()
          .single();

      final updatedBarge = Barge.fromJson(response);

      // Update in cache
      final index = _bargesCache.indexWhere((b) => b.id == id);
      if (index != -1) {
        _bargesCache[index] = updatedBarge;
        _bargesCache.sort((a, b) => a.name.compareTo(b.name));
      }
      _bargesController.add(_bargesCache);

      debugPrint('✅ Barge updated: ${updatedBarge.name}');
      return updatedBarge;
    } catch (e) {
      debugPrint('❌ Error updating barge: $e');
      rethrow;
    }
  }

  Future<void> deleteBarge(String id) async {
    try {
      await SupabaseService.client.from('barge').delete().eq('id', id);

      _bargesCache.removeWhere((b) => b.id == id);
      _bargesController.add(_bargesCache);

      debugPrint('✅ Barge deleted: $id');
    } catch (e) {
      debugPrint('❌ Error deleting barge: $e');
      rethrow;
    }
  }

  // =====================================================
  // QUEUE STATUS OPERATIONS
  // =====================================================

  Future<void> loadQueueStatus({int limit = 50}) async {
    try {
      final response = await SupabaseService.client
          .from('queue_status')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      _queueStatusCache =
          (response as List).map((item) => QueueStatus.fromJson(item)).toList();
      _queueStatusController.add(_queueStatusCache);
      debugPrint('✅ Queue status loaded: ${_queueStatusCache.length}');
    } catch (e) {
      debugPrint('❌ Error loading queue status: $e');
      _queueStatusController.addError(e);
    }
  }

  Future<QueueStatus?> createQueueStatus(QueueStatus status) async {
    try {
      final response = await SupabaseService.client
          .from('queue_status')
          .insert(status.toJson())
          .select()
          .single();

      final newStatus = QueueStatus.fromJson(response);
      _queueStatusCache.insert(0, newStatus); // Add to beginning (newest first)
      _queueStatusController.add(_queueStatusCache);

      debugPrint('✅ Queue status created for port: ${newStatus.port}');
      return newStatus;
    } catch (e) {
      debugPrint('❌ Error creating queue status: $e');
      rethrow;
    }
  }

  Future<void> deleteQueueStatus(String id) async {
    try {
      await SupabaseService.client.from('queue_status').delete().eq('id', id);

      _queueStatusCache.removeWhere((q) => q.id == id);
      _queueStatusController.add(_queueStatusCache);

      debugPrint('✅ Queue status deleted: $id');
    } catch (e) {
      debugPrint('❌ Error deleting queue status: $e');
      rethrow;
    }
  }

  // =====================================================
  // SCHEDULE OPERATIONS
  // =====================================================

  Future<void> loadSchedules() async {
    try {
      final response = await SupabaseService.client
          .from('schedules')
          .select()
          .order('day_of_week');

      _schedulesCache =
          (response as List).map((item) => Schedule.fromJson(item)).toList();

      // Load barge names
      await _populateBargeNames();

      _schedulesController.add(_schedulesCache);
      debugPrint('✅ Schedules loaded: ${_schedulesCache.length}');
    } catch (e) {
      debugPrint('❌ Error loading schedules: $e');
      _schedulesController.addError(e);
    }
  }

  Future<void> _populateBargeNames() async {
    try {
      for (int i = 0; i < _schedulesCache.length; i++) {
        if (_schedulesCache[i].bargeName == null ||
            _schedulesCache[i].bargeName!.isEmpty) {
          final barge = _bargesCache.firstWhere(
            (b) => b.id == _schedulesCache[i].bargeId,
            orElse: () => Barge(
              id: '',
              name: 'Unknown',
              vehicleCapacity: 0,
              passengerCapacity: 0,
              status: '',
            ),
          );
          _schedulesCache[i] =
              _schedulesCache[i].copyWith(bargeName: barge.name);
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error populating barge names: $e');
    }
  }

  Future<Schedule?> createSchedule(Schedule schedule) async {
    try {
      final response = await SupabaseService.client
          .from('schedules')
          .insert(schedule.toJson())
          .select()
          .single();

      final newSchedule = Schedule.fromJson(response);

      // Add barge name
      final barge = _bargesCache.firstWhere(
        (b) => b.id == newSchedule.bargeId,
        orElse: () => Barge(
          id: '',
          name: 'Unknown',
          vehicleCapacity: 0,
          passengerCapacity: 0,
          status: '',
        ),
      );
      final scheduleWithName = newSchedule.copyWith(bargeName: barge.name);

      _schedulesCache.add(scheduleWithName);
      _schedulesController.add(_schedulesCache);

      debugPrint('✅ Schedule created for barge: ${scheduleWithName.bargeName}');
      return scheduleWithName;
    } catch (e) {
      debugPrint('❌ Error creating schedule: $e');
      rethrow;
    }
  }

  Future<Schedule?> updateSchedule(String id, Schedule schedule) async {
    try {
      final response = await SupabaseService.client
          .from('schedules')
          .update(schedule.toJson())
          .eq('id', id)
          .select()
          .single();

      final updatedSchedule = Schedule.fromJson(response);

      // Add barge name
      final barge = _bargesCache.firstWhere(
        (b) => b.id == updatedSchedule.bargeId,
        orElse: () => Barge(
          id: '',
          name: 'Unknown',
          vehicleCapacity: 0,
          passengerCapacity: 0,
          status: '',
        ),
      );
      final scheduleWithName = updatedSchedule.copyWith(bargeName: barge.name);

      // Update in cache
      final index = _schedulesCache.indexWhere((s) => s.id == id);
      if (index != -1) {
        _schedulesCache[index] = scheduleWithName;
      }
      _schedulesController.add(_schedulesCache);

      debugPrint('✅ Schedule updated: ${scheduleWithName.bargeName}');
      return scheduleWithName;
    } catch (e) {
      debugPrint('❌ Error updating schedule: $e');
      rethrow;
    }
  }

  Future<void> deleteSchedule(String id) async {
    try {
      await SupabaseService.client.from('schedules').delete().eq('id', id);

      _schedulesCache.removeWhere((s) => s.id == id);
      _schedulesController.add(_schedulesCache);

      debugPrint('✅ Schedule deleted: $id');
    } catch (e) {
      debugPrint('❌ Error deleting schedule: $e');
      rethrow;
    }
  }

  // =====================================================
  // SEARCH OPERATIONS
  // =====================================================

  List<Barge> searchBarges(String query) {
    if (query.isEmpty) return _bargesCache;
    return _bargesCache
        .where((barge) =>
            barge.name.toLowerCase().contains(query.toLowerCase()) ||
            barge.id.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<QueueStatus> searchQueueStatus(String query) {
    if (query.isEmpty) return _queueStatusCache;
    return _queueStatusCache
        .where((status) =>
            status.port.toLowerCase().contains(query.toLowerCase()) ||
            status.weatherCondition.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<Schedule> searchSchedules(String query) {
    if (query.isEmpty) return _schedulesCache;
    return _schedulesCache
        .where((schedule) =>
            schedule.bargeName?.toLowerCase().contains(query.toLowerCase()) ??
            false ||
                schedule.dayOfWeek
                    .toLowerCase()
                    .contains(query.toLowerCase()) ||
                schedule.originPort.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // =====================================================
  // GETTERS
  // =====================================================

  List<Barge> get bargesCache => _bargesCache;
  List<QueueStatus> get queueStatusCache => _queueStatusCache;
  List<Schedule> get schedulesCache => _schedulesCache;

  // =====================================================
  // CLEANUP
  // =====================================================

  void dispose() {
    _bargesController.close();
    _queueStatusController.close();
    _schedulesController.close();
  }
}
