import 'package:flutter_test/flutter_test.dart';
import 'package:nakhla_store/domain/models/user_profile.dart';

void main() {
  group('UserProfile & UserRole', () {
    test('maps roles and staff permissions accurately', () {
      expect(UserRole.fromString('admin').isStaffOrAdmin, isTrue);
      expect(UserRole.fromString('manager').isStaffOrAdmin, isTrue);
      expect(UserRole.fromString('staff').isStaffOrAdmin, isTrue);
      expect(UserRole.fromString('customer').isStaffOrAdmin, isFalse);
      expect(UserRole.fromString(null), UserRole.customer);
    });

    test('deserializes and updates UserProfile cleanly', () {
      final profile = UserProfile.fromMap({
        'email': 'owner@nakhlaandco.pk',
        'displayName': 'Usama',
        'phone': '03001234567',
        'whatsapp': '03001234567',
        'role': 'admin',
        'isActive': true,
      }, 'uid_1');

      expect(profile.uid, 'uid_1');
      expect(profile.isAdmin, isTrue);
      expect(profile.isStaffOrAdmin, isTrue);

      final updated = profile.copyWith(displayName: 'Usama A.');
      expect(updated.displayName, 'Usama A.');
      expect(updated.email, 'owner@nakhlaandco.pk');
    });
  });
}
