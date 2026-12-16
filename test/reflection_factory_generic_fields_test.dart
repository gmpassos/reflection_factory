import 'package:reflection_factory/reflection_factory.dart';
import 'package:test/test.dart';

import 'src/generic_fields_fixture.dart';
import 'src/generic_fields_sub_fixture.dart';
import 'src/instantiate_fixture.dart';

/// A field declared with a class type parameter (`T? value`, `List<T> items`
/// in `TestBoxGF<T>`), inherited by a class that gives it a type argument
/// (`TestMemberBoxGF extends TestBoxGF<TestMemberGF>`): its `TypeReflection`
/// is of the type argument, so a JSON value is decoded to it.
///
/// Before `2.14.1` it was `dynamic` (as declared): the raw JSON value was
/// passed to the setter, which threw a `TypeError` whenever the value had to
/// be converted (a `Map` to an entity, a `String` to a `DateTime`, a JSON
/// `List<dynamic>` to a `List<int>`, ...).
void main() {
  final member = <String, Object?>{'name': 'Ana', 'age': 30};

  group('Inherited generic fields: TypeReflection', () {
    test('with the type argument of the reflected class', () {
      Type? typeOf(ClassReflection reflection, String field) =>
          reflection.field(field)!.type.type;

      List<Type?> argumentsOf(ClassReflection reflection, String field) =>
          reflection.field(field)!.type.arguments.map((a) => a.type).toList();

      var memberBox = TestMemberBoxGF$reflection();
      expect(typeOf(memberBox, 'value'), equals(TestMemberGF));
      expect(typeOf(memberBox, 'items'), equals(List));
      expect(argumentsOf(memberBox, 'items'), equals([TestMemberGF]));

      expect(typeOf(TestDateBoxGF$reflection(), 'value'), equals(DateTime));
      expect(typeOf(TestLevelBoxGF$reflection(), 'value'), equals(TestLevelGF));
      expect(typeOf(TestIntBoxGF$reflection(), 'value'), equals(int));
      expect(argumentsOf(TestIntBoxGF$reflection(), 'items'), equals([int]));
    });

    test('`dynamic` through a generic class (any type argument)', () {
      // The class that declares them:
      var box = TestBoxGF$reflection();
      expect(box.field('value')!.type.isDynamicType, isTrue);
      expect(box.field('items')!.type.type, equals(List));
      expect(box.field('items')!.type.arguments.single.isDynamicType, isTrue);

      // A generic subclass passing its `T` on: not its bound (`Object`).
      var sub = TestSubBoxGF$reflection();
      expect(sub.field('value')!.type.isDynamicType, isTrue);
      expect(sub.field('items')!.type.arguments.single.isDynamicType, isTrue);
    });

    test('a type argument the generating library can\'t name: `dynamic`', () {
      // `TestSpecialAccountBoxGF extends TestAccountBoxGF`, in a library that
      // doesn't import `TestAccountWithReflection`: its generated part
      // compiles (this test does), with the inherited fields as `dynamic`.
      var special = TestSpecialAccountBoxGF$reflection();
      expect(special.field('value')!.type.isDynamicType, isTrue);
      expect(
        special.field('items')!.type.arguments.single.isDynamicType,
        isTrue,
      );

      // A value already of the type is still set:
      var account = TestAccountWithReflection.basic('Joe', 'j@mail');
      var box = TestSpecialAccountBoxGF();
      // (`<dynamic>`: the field's static type, as reflected here.)
      special.withObject(box).setField<dynamic>('value', account);
      expect(box.value, same(account));
    });

    test('`nullable` follows the type argument (`late T` as `int?`)', () {
      var field = TestNullableIntLateBoxGF$reflection().field('last')!;
      expect(field.type.type, equals(int));
      expect(field.nullable, isTrue);

      var box = TestNullableIntLateBoxGF$fromJson({'last': null});
      expect(box.last, isNull);
      expect(TestNullableIntLateBoxGF$fromJson({'last': '3'}).last, equals(3));

      // Through the generic class, as declared (`T`, not nullable):
      expect(TestLateBoxGF$reflection().field('last')!.nullable, isFalse);
    });

    test('a generic class fixing the superclass type argument', () {
      // `TestMemberTaggedBoxGF<M> extends TestBoxGF<TestMemberGF>`: the
      // inherited fields have the fixed type argument; its own `M` stays
      // `dynamic`.
      var tagged = TestMemberTaggedBoxGF$reflection();
      expect(tagged.field('value')!.type.type, equals(TestMemberGF));
      expect(
        tagged.field('items')!.type.arguments.single.type,
        equals(TestMemberGF),
      );
      expect(tagged.field('tag')!.type.isDynamicType, isTrue);

      var box = TestMemberTaggedBoxGF$fromJson({
        'value': member,
        'items': [member],
        'tag': 'x',
      });
      expect(box.value, isA<TestMemberGF>());
      expect(box.items.single.name, equals('Ana'));
      expect(box.tag, equals('x'));
    });

    test('a type argument from another library is a dependency', () {
      // `TestAccountWithReflection` (another library) is reached only through
      // the inherited fields' types, so its reflection is registered with
      // this library's ones ("Dependency reflections"):
      expect(
        TestAccountBoxGF$reflection().siblingsClassReflection().map(
          (r) => r.classType,
        ),
        contains(TestAccountWithReflection),
      );

      var box = TestAccountBoxGF$fromJson({
        'value': {'name': 'Joe', 'email': 'j@mail'},
      });
      expect(box.value, isA<TestAccountWithReflection>());
      expect(box.value!.email, equals('j@mail'));
    });
  });

  group('Inherited generic fields: JSON decoding', () {
    test('an entity', () {
      var box = TestMemberBoxGF$fromJson({'value': member});
      expect(box.value, isA<TestMemberGF>());
      expect((box.value!.name, box.value!.age), equals(('Ana', 30)));
    });

    test('a list of entities', () {
      var box = TestMemberBoxGF$fromJson({
        'items': [member, member],
      });
      expect(box.items, isA<List<TestMemberGF>>());
      expect(box.items.map((m) => m.name), equals(['Ana', 'Ana']));
    });

    test('a DateTime', () {
      var box = TestDateBoxGF$fromJson({
        'value': '2026-12-16T10:00:00.000Z',
        'items': ['2026-01-02T00:00:00.000Z'],
      });
      expect(box.value, equals(DateTime.utc(2026, 12, 16, 10)));
      expect(box.items, equals([DateTime.utc(2026, 1, 2)]));
    });

    test('an enum', () {
      var box = TestLevelBoxGF$fromJson({
        'value': 'high',
        'items': ['low', 'high'],
      });
      expect(box.value, equals(TestLevelGF.high));
      expect(box.items, equals([TestLevelGF.low, TestLevelGF.high]));
    });

    test('an int from a String', () {
      var box = TestIntBoxGF$fromJson({
        'value': '42',
        'items': ['1', 2],
      });
      expect(box.value, equals(42));
      expect(box.items, equals([1, 2]));
    });

    // Before `2.14.1`, only `value` decoded: a JSON list is a `List<dynamic>`,
    // which threw when set to the `List<int>` field.
    test('a value already of the type', () {
      var box = TestIntBoxGF$fromJson({
        'value': 42,
        'items': [1, 2],
      });
      expect(box.value, equals(42));
      expect(box.items, equals([1, 2]));
    });

    test('round trip', () {
      var box = TestMemberBoxGF$fromJson({
        'value': member,
        'items': [member],
      });
      var again = TestMemberBoxGF$fromJson(box.toJsonMap()!);
      expect(again.toJsonMap(), equals(box.toJsonMap()));
    });

    test('through constructor parameters (already of the type argument)', () {
      var page = TestMemberPageGF$fromJson({
        'items': [member],
        'first': member,
      });
      expect(page.items.single, isA<TestMemberGF>());
      expect(page.first!.name, equals('Ana'));
    });
  });
}
