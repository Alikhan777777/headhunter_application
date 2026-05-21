import 'package:headhunter/models/post.dart';
import 'package:test/test.dart';

void main() {
  group('Candidate', () {
    test('can instantiate', () {
      // Arrange
      late Candidate instance;
      // Act
      instance = const Candidate();
      // Assert
      expect(instance, isNotNull);
    });

    test('can set default properties', () {
      // Arrange / Act
      const instance = Candidate();
      // Assert
      expect(instance.id, equals(''));
      expect(instance.firstName, equals(''));
      expect(instance.lastName, equals(''));
      expect(instance.headline, equals(''));
      expect(instance.bio, equals(''));
      expect(instance.profileImageUrl, equals(''));
      expect(instance.skills, equals(const <String>[]));
      expect(instance.yearsExperience, equals(0));
      expect(instance.matchScore, equals(0));
    });

    test('can receive parameters', () {
      // Arrange
      const id = 'candidate-1';
      const firstName = 'Alice';
      const lastName = 'Johnson';
      const headline = 'Senior Flutter Developer';
      const bio = 'Builds polished mobile apps.';
      const profileImageUrl = 'assets/profile_pics/alice.webp';
      const skills = <String>['Flutter', 'Dart'];
      const yearsExperience = 7;
      const matchScore = 95.0;
      // Act
      const instance = Candidate(
        id: id,
        firstName: firstName,
        lastName: lastName,
        headline: headline,
        bio: bio,
        profileImageUrl: profileImageUrl,
        skills: skills,
        yearsExperience: yearsExperience,
        matchScore: matchScore,
      );
      // Assert
      expect(instance.id, equals(id));
      expect(instance.firstName, equals(firstName));
      expect(instance.lastName, equals(lastName));
      expect(instance.headline, equals(headline));
      expect(instance.bio, equals(bio));
      expect(instance.profileImageUrl, equals(profileImageUrl));
      expect(instance.skills, equals(skills));
      expect(instance.yearsExperience, equals(yearsExperience));
      expect(instance.matchScore, equals(matchScore));
    });

    test('can instantiate from JSON', () {
      // Arrange
      final jsonMap = <String, dynamic>{
        'id': 'candidate-1',
        'first_name': 'Alice',
        'last_name': 'Johnson',
        'headline': 'Senior Flutter Developer',
        'bio': 'Builds polished mobile apps.',
        'profile_image_url': 'assets/profile_pics/alice.webp',
        'skills': ['Flutter', 'Dart'],
        'years_experience': 7,
        'match_score': 95,
      };
      // Act
      final instance = Candidate.fromJson(jsonMap);
      // Assert
      expect(instance.id, equals('candidate-1'));
      expect(instance.firstName, equals('Alice'));
      expect(instance.lastName, equals('Johnson'));
      expect(instance.headline, equals('Senior Flutter Developer'));
      expect(instance.bio, equals('Builds polished mobile apps.'));
      expect(instance.profileImageUrl, equals('assets/profile_pics/alice.webp'));
      expect(instance.skills, equals(<String>['Flutter', 'Dart']));
      expect(instance.yearsExperience, equals(7));
      expect(instance.matchScore, equals(95.0));
    });
  });
}
