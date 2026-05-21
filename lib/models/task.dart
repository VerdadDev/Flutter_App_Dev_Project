import 'package:flutter/material.dart';

/// Domain model representing a single study task.
///
/// Instances are created from UI form input and persisted to SQLite (and
/// optionally Firestore) via [toMap] / [fromMap]. Because SQLite has no
/// native time or color types, [TimeOfDay] values are split into hour/minute
/// integers and [Color] is stored as its ARGB integer.
class Task {
  String id;
  String title;
  String description;
  String category;

  /// Days of the week this task repeats on (e.g. ['Mon', 'Wed', 'Fri']).
  /// Empty when [repeat] is false.
  List<String> repeatDays;

  TimeOfDay startTime;
  TimeOfDay endTime;

  bool isDone;
  /// Whether this task recurs on the days listed in [repeatDays].
  bool repeat;

  Color color;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.repeatDays,
    required this.startTime,
    required this.endTime,
    this.isDone = false,
    this.repeat = false,
    required this.color,
  });

  /// Serializes the task to a flat map suitable for SQLite insertion.
  ///
  /// - [repeatDays] is joined to a comma-separated string (SQLite has no
  ///   array type).
  /// - [TimeOfDay] is split into separate hour/minute integer columns.
  /// - Booleans are stored as 0/1 integers.
  /// - [Color] is stored as its raw ARGB [int] value.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,

      // Join list to comma-separated string for SQLite TEXT column
      'repeatDays': repeatDays.join(','),

      'startHour': startTime.hour,
      'startMinute': startTime.minute,

      'endHour': endTime.hour,
      'endMinute': endTime.minute,

      // SQLite has no boolean — 1 = true, 0 = false
      'isDone': isDone ? 1 : 0,
      'repeat': repeat ? 1 : 0,

      // Store the full ARGB integer so the exact color is preserved
      'color': color.value,
    };
  }

  /// Deserializes a SQLite (or Firestore) map back into a [Task].
  ///
  /// Handles the following edge cases:
  /// - [repeatDays]: an empty or null string produces an empty list.
  /// - [color]: the map value may arrive as an [int] or a numeric [String]
  ///   (Firestore can coerce types); falls back to the default blue if parsing
  ///   fails.
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],

      // Split comma-separated string back to list; guard against null/empty
      repeatDays: (map['repeatDays'] as String? ?? '').isEmpty
          ? []
          : (map['repeatDays'] as String).split(','),

      startTime: TimeOfDay(hour: map['startHour'], minute: map['startMinute']),

      endTime: TimeOfDay(hour: map['endHour'], minute: map['endMinute']),

      isDone: map['isDone'] == 1,
      repeat: map['repeat'] == 1,

      // Accept both int and string representations of the color value
      color: Color(
        map['color'] is int
            ? map['color']
            : int.tryParse(map['color'].toString()) ?? 0xFF3B5BDB,
      ),
    );
  }
}
