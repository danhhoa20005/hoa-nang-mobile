import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/shell/session_scope.dart';
import 'package:school_mobile/features/auth/data/mappers/auth_mapper.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';

void main() {
  AuthUser user(Map<String, Object?> parentInfo) => AuthMapper.user({
    '_id': 'fixture-parent',
    'username': 'fixture-parent',
    'role': 'parent',
    'parentInfo': parentInfo,
  });

  test('SEC-01: absent/null/malformed child metadata remains unknown; explicit empty is authoritative', () {
    for (final metadata in <Map<String, Object?>>[
      {},
      {'studentIds': null},
      {'studentIds': 'invalid'},
      {
        'studentIds': [null],
      },
      {
        'studentIds': ['child-a', 7],
      },
      {
        'studentIds': [' '],
      },
    ]) {
      final mapped = user(metadata);
      expect(mapped.linkedStudentIdsProvided, isFalse, reason: '$metadata');
      expect(mapped.copyWith(fullName: 'Fixture name').linkedStudentIdsProvided, isFalse);
    }
    final empty = user({'studentIds': <String>[]});
    expect(empty.linkedStudentIdsProvided, isTrue);
    expect(empty.linkedStudentIds, isEmpty);
    expect(empty.copyWith(fullName: 'Fixture name').linkedStudentIdsProvided, isTrue);
  });

  test('SEC-01: valid scalar and populated IDs normalize without trusting a display name as ID', () {
    final mapped = user({
      'studentIds': [
        ' child-b ',
        {'_id': 'child-a'},
        {'id': 'child-b'},
      ],
    });
    expect(mapped.linkedStudentIdsProvided, isTrue);
    expect(mapped.linkedStudentIds, ['child-a', 'child-b']);
    expect(() => mapped.linkedStudentIds.add('child-c'), throwsUnsupportedError);
    expect(
      user({
        'studentIds': [
          {'name': 'Fixture child'},
        ],
      }).linkedStudentIdsProvided,
      isFalse,
    );
  });

  test('SEC-01: scope equality ignores ordering and distinguishes unknown from authoritative empty', () {
    const tenant = Tenant(id: 'fixture', code: 'FIXTURE', name: 'Fixture', status: 'active');
    final before = AuthSession(
      user: user({
        'studentIds': ['child-a', 'child-b'],
      }),
      tenant: tenant,
    );
    final reordered = AuthSession(
      user: user({
        'studentIds': ['child-b', 'child-a'],
      }),
      tenant: tenant,
    );
    final empty = AuthSession(user: user({'studentIds': <String>[]}), tenant: tenant);
    final unknown = AuthSession(user: user({}), tenant: tenant);
    expect(didParentChildAuthorizationChange(before, reordered), isFalse);
    expect(didParentChildAuthorizationChange(before, empty), isTrue);
    expect(didParentChildAuthorizationChange(unknown, empty), isTrue);
    expect(unknown, isNot(empty));
  });
}
