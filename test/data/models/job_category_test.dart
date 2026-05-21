import 'package:headhunter/models/food_category.dart';
import 'package:test/test.dart';

void main() {
  group('JobCategory', () {
    test('can instantiate', () {
      // Arrange
      late JobCategory instance;
      // Act
      instance = const JobCategory();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = JobCategory();
      // Assert
      expect(instance.name, equals(''));
      expect(instance.imageUrl, equals(''));
    });

    test('can receive parameters', () {
      // Arrange
      const name = 'Mobile';
      const imageUrl = 'assets/categories/mobile.webp';
      // Act
      const instance = JobCategory(name: name, imageUrl: imageUrl);
      // Assert
      expect(instance.name, equals(name));
      expect(instance.imageUrl, equals(imageUrl));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'name': 'Mobile',
        'image_url': 'assets/categories/mobile.webp',
      };
      // Act
      final instance = JobCategory.fromJson(jsonMap);
      // Assert
      expect(instance.name, equals('Mobile'));
      expect(instance.imageUrl, equals('assets/categories/mobile.webp'));
    });
  });
}
