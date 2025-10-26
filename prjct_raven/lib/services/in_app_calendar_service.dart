import 'dart:convert';
import '../models/calendar_event.dart';
import '../services/preferences_service.dart';
import '../services/debug_service.dart';
import '../services/notification_service.dart';

/// Service for managing in-app calendar events
class InAppCalendarService {
  static final InAppCalendarService _instance = InAppCalendarService._internal();
  factory InAppCalendarService() => _instance;
  InAppCalendarService._internal();

  final PreferencesService _prefs = PreferencesService();
  final DebugService _debug = DebugService();
  final NotificationService _notifications = NotificationService();
  
  static const String _storageKey = 'in_app_calendar_events';

  // ============================================================================
  // CRUD OPERATIONS
  // ============================================================================

  /// Get all events
  Future<List<CalendarEvent>> getEvents() async {
    try {
      final jsonString = _prefs.getString(_storageKey);
      if (jsonString == null) {
        _debug.info('No events found in storage', source: 'InAppCalendarService');
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      final events = jsonList.map((json) => CalendarEvent.fromJson(json)).toList();
      
      _debug.info('Loaded ${events.length} events from storage', source: 'InAppCalendarService');
      return events;
    } catch (e) {
      _debug.error('Error loading events: $e', source: 'InAppCalendarService');
      return [];
    }
  }

  /// Get events for a specific date
  Future<List<CalendarEvent>> getEventsForDate(DateTime date) async {
    final allEvents = await getEvents();
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    return allEvents.where((event) {
      final eventDateOnly = DateTime(event.date.year, event.date.month, event.date.day);
      return eventDateOnly == dateOnly;
    }).toList()
      ..sort((a, b) {
        // Sort by time if both have time
        if (a.time != null && b.time != null) {
          final aMinutes = a.time!.hour * 60 + a.time!.minute;
          final bMinutes = b.time!.hour * 60 + b.time!.minute;
          return aMinutes.compareTo(bMinutes);
        }
        // All-day events come first
        if (a.isAllDay && !b.isAllDay) return -1;
        if (!a.isAllDay && b.isAllDay) return 1;
        return 0;
      });
  }

  /// Get upcoming events (from today onwards)
  /// For recurring events, only show the NEXT upcoming occurrence
  Future<List<CalendarEvent>> getUpcomingEvents({int days = 30}) async {
    final allEvents = await getEvents();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDate = today.add(Duration(days: days));
    
    final upcomingEvents = <CalendarEvent>[];
    
    for (final event in allEvents) {
      if (event.isRecurring) {
        // For recurring events, only add the NEXT occurrence after now
        final nextOccurrence = event.getNextOccurrence(after: now);
        
        if (nextOccurrence != null && nextOccurrence.isBefore(endDate)) {
          // Create a new event for the next occurrence with the same properties
          upcomingEvents.add(event.copyWith(
            date: nextOccurrence,
          ));
          
          _debug.debug(
            'Added next occurrence of recurring event "${event.title}": $nextOccurrence',
            source: 'InAppCalendarService'
          );
        }
      } else {
        // For non-recurring events, add if within range
        final eventDate = DateTime(event.date.year, event.date.month, event.date.day);
        if (eventDate.isAfter(today.subtract(const Duration(days: 1))) && 
            eventDate.isBefore(endDate)) {
          upcomingEvents.add(event);
        }
      }
    }
    
    // Sort by date and time
    upcomingEvents.sort((a, b) => a.fullDateTime.compareTo(b.fullDateTime));
    
    _debug.debug(
      'Generated ${upcomingEvents.length} upcoming events ($days days, recurring events show next occurrence only)',
      source: 'InAppCalendarService'
    );
    
    return upcomingEvents;
  }

  /// Add a new event
  Future<void> addEvent(CalendarEvent event) async {
    try {
      _debug.info(
        'Adding event: "${event.title}" on ${event.formatDate()} at ${event.formatTime()}',
        source: 'InAppCalendarService'
      );
      
      final events = await getEvents();
      events.add(event);
      await _saveEvents(events);
      
      _debug.debug(
        'Event saved to storage - ID: ${event.id}',
        source: 'InAppCalendarService'
      );
      
      // Schedule notification(s)
      if (event.isRecurring) {
        // For recurring events, schedule notification for the next occurrence
        final nextOccurrence = event.getNextOccurrence();
        if (nextOccurrence != null) {
          final notificationTime = nextOccurrence.subtract(const Duration(days: 1));
          _debug.info(
            'Scheduling recurring event notification for "${event.title}" - Next occurrence: $nextOccurrence, Notification at: $notificationTime',
            source: 'InAppCalendarService'
          );
          // Create a temporary event for the next occurrence
          final nextEvent = event.copyWith(date: nextOccurrence);
          await _notifications.scheduleEventNotification(nextEvent);
        } else {
          _debug.info(
            'No future occurrences for recurring event "${event.title}"',
            source: 'InAppCalendarService'
          );
        }
      } else {
        // For one-time events, schedule single notification
        final notificationTime = event.fullDateTime.subtract(const Duration(days: 1));
        _debug.info(
          'Scheduling notification for event "${event.title}" - Notification ID: ${event.id.hashCode}, Time: $notificationTime',
          source: 'InAppCalendarService'
        );
        await _notifications.scheduleEventNotification(event);
      }
      
      _debug.info(
        '✅ Event added successfully: "${event.title}"',
        source: 'InAppCalendarService'
      );
    } catch (e) {
      _debug.error('❌ Error adding event: $e', source: 'InAppCalendarService');
      rethrow;
    }
  }

  /// Update an existing event
  Future<void> updateEvent(CalendarEvent updatedEvent) async {
    try {
      _debug.info(
        'Updating event: "${updatedEvent.title}" (ID: ${updatedEvent.id})',
        source: 'InAppCalendarService'
      );
      
      final events = await getEvents();
      final index = events.indexWhere((e) => e.id == updatedEvent.id);
      
      if (index != -1) {
        events[index] = updatedEvent;
        await _saveEvents(events);
        
        _debug.debug('Event updated in storage', source: 'InAppCalendarService');
        
        // Cancel old notification and schedule new one(s)
        _debug.info(
          'Rescheduling notification - Cancelling old notification ID: ${updatedEvent.id.hashCode}',
          source: 'InAppCalendarService'
        );
        await _notifications.cancelEventNotification(updatedEvent.id);
        
        // Schedule notification(s) for updated event
        if (updatedEvent.isRecurring) {
          // For recurring events, schedule notification for the next occurrence
          final nextOccurrence = updatedEvent.getNextOccurrence();
          if (nextOccurrence != null) {
            final notificationTime = nextOccurrence.subtract(const Duration(days: 1));
            _debug.info(
              'Scheduling recurring event notification for "${updatedEvent.title}" - Next occurrence: $nextOccurrence, Notification at: $notificationTime',
              source: 'InAppCalendarService'
            );
            final nextEvent = updatedEvent.copyWith(date: nextOccurrence);
            await _notifications.scheduleEventNotification(nextEvent);
          }
        } else {
          final notificationTime = updatedEvent.fullDateTime.subtract(const Duration(days: 1));
          _debug.info(
            'Scheduling new notification for "${updatedEvent.title}" at $notificationTime',
            source: 'InAppCalendarService'
          );
          await _notifications.scheduleEventNotification(updatedEvent);
        }
        
        _debug.info(
          '✅ Event updated successfully: "${updatedEvent.title}"',
          source: 'InAppCalendarService'
        );
      } else {
        _debug.warning(
          '⚠️ Event not found for update: ${updatedEvent.id}',
          source: 'InAppCalendarService'
        );
      }
    } catch (e) {
      _debug.error('❌ Error updating event: $e', source: 'InAppCalendarService');
      rethrow;
    }
  }

  /// Delete an event
  Future<void> deleteEvent(String eventId) async {
    try {
      _debug.info(
        'Deleting event - ID: $eventId',
        source: 'InAppCalendarService'
      );
      
      final events = await getEvents();
      final eventToDelete = events.firstWhere((e) => e.id == eventId, orElse: () => throw Exception('Event not found'));
      
      events.removeWhere((e) => e.id == eventId);
      await _saveEvents(events);
      
      _debug.debug('Event removed from storage', source: 'InAppCalendarService');
      
      // Cancel notification
      _debug.info(
        'Cancelling notification for deleted event - Notification ID: ${eventId.hashCode}',
        source: 'InAppCalendarService'
      );
      await _notifications.cancelEventNotification(eventId);
      
      _debug.info(
        '✅ Event deleted successfully: "${eventToDelete.title}" (ID: $eventId)',
        source: 'InAppCalendarService'
      );
    } catch (e) {
      _debug.error('❌ Error deleting event: $e', source: 'InAppCalendarService');
      rethrow;
    }
  }

  /// Save events to storage
  Future<void> _saveEvents(List<CalendarEvent> events) async {
    try {
      final jsonList = events.map((e) => e.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await _prefs.setString(_storageKey, jsonString);
      _debug.debug('Saved ${events.length} events to storage', source: 'InAppCalendarService');
    } catch (e) {
      _debug.error('Error saving events: $e', source: 'InAppCalendarService');
      rethrow;
    }
  }

  /// Clear all events (for testing/debugging)
  Future<void> clearAllEvents() async {
    await _prefs.remove(_storageKey);
    _debug.info('Cleared all events', source: 'InAppCalendarService');
  }
}
