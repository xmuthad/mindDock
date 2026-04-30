import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_dock/models/tag.dart';

void main() {
  group('Tag Model', () {
    test('should create Tag with required fields', () {
      const tag = Tag(
        name: 'Work',
        colorValue: 0xFFFF0000,
      );

      expect(tag.id, isNull);
      expect(tag.name, 'Work');
      expect(tag.colorValue, 0xFFFF0000);
    });

    test('should create Tag with all fields', () {
      const tag = Tag(
        id: 1,
        name: 'Important',
        colorValue: 0xFF00FF00,
      );

      expect(tag.id, 1);
      expect(tag.name, 'Important');
    });

    test('color getter should return correct Color', () {
      const tag = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFF0000FF,
      );

      expect(tag.color, const Color(0xFF0000FF));
    });

    test('copyWith should create new instance with updated fields', () {
      const original = Tag(
        id: 1,
        name: 'Original',
        colorValue: 0xFFFF0000,
      );

      final copied = original.copyWith(
        name: 'Updated',
        colorValue: 0xFF00FF00,
      );

      expect(copied.id, 1);
      expect(copied.name, 'Updated');
      expect(copied.colorValue, 0xFF00FF00);
      expect(original.name, 'Original');
    });

    test('toMap should convert to map correctly', () {
      const tag = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );

      final map = tag.toMap();

      expect(map['id'], 1);
      expect(map['name'], 'Test');
      expect(map['color'], 0xFFFF0000);
    });

    test('toMap should not include id when null', () {
      const tag = Tag(
        name: 'Test',
        colorValue: 0xFFFF0000,
      );

      final map = tag.toMap();

      expect(map.containsKey('id'), false);
    });

    test('fromMap should create from map correctly', () {
      final map = {
        'id': 1,
        'name': 'Test Tag',
        'color': 0xFF00FF00,
      };

      final tag = Tag.fromMap(map);

      expect(tag.id, 1);
      expect(tag.name, 'Test Tag');
      expect(tag.colorValue, 0xFF00FF00);
    });

    test('should support equality', () {
      const tag1 = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );
      const tag2 = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );

      expect(tag1, equals(tag2));
    });

    test('should not be equal with different id', () {
      const tag1 = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );
      const tag2 = Tag(
        id: 2,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );

      expect(tag1, isNot(equals(tag2)));
    });

    test('hashCode should be consistent', () {
      const tag1 = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );
      const tag2 = Tag(
        id: 1,
        name: 'Test',
        colorValue: 0xFFFF0000,
      );

      expect(tag1.hashCode, equals(tag2.hashCode));
    });
  });
}
