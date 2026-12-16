import 'package:test/test.dart';

import 'src/primary_constructors_fixture.dart';

/// Primary constructors (Dart 3.14): the fields they declare and the
/// constructor itself are reflected as for an ordinary declaration, so
/// instantiation and JSON decoding/encoding work unchanged.
void main() {
  group('Primary constructors', () {
    test('positional: fields and constructor', () {
      var reflection = TestPointPC$reflection();

      expect(reflection.fieldsNames, equals(['x', 'y']));
      expect(reflection.field('x')!.isFinal, isTrue);
      expect(reflection.field('x')!.type.type, equals(int));

      var constructor = reflection.constructor('')!;
      expect(
        constructor.allParameters.map((p) => (p.name, p.type.type, p.required)),
        equals([('x', int, true), ('y', int, true)]),
      );

      var p = reflection.createInstanceFromMap({'x': 1, 'y': 2})!;
      expect((p.x, p.y), equals((1, 2)));
      expect(TestPointPC(3, 4).toJson(), equals({'x': 3, 'y': 4}));
    });

    test('`var`/`final`, named, default and nullable parameters', () {
      var reflection = TestPersonPC$reflection();

      expect(reflection.fieldsNames, containsAll(['name', 'age', 'email']));
      // `var` declares a settable field, `final` a final one:
      expect(reflection.field('name')!.isFinal, isFalse);
      expect(reflection.field('email')!.isFinal, isFalse);
      expect(reflection.field('age')!.isFinal, isTrue);
      expect(reflection.field('email')!.nullable, isTrue);

      var params = {
        for (var p in reflection.constructor('')!.allParameters) p.name: p,
      };
      expect(params['name']!.required, isTrue);
      expect(params['age']!.required, isFalse);
      expect(params['age']!.defaultValue, equals(18));
      expect(params['email']!.nullable, isTrue);

      // The default of an omitted parameter:
      var person = reflection.createInstanceFromMap({'name': 'Ana'})!;
      expect((person.name, person.age, person.email), ('Ana', 18, null));

      // A `var` field, set through its reflection:
      TestPersonPC$reflection(person).field('name')!.set('Bia');
      expect(person.name, equals('Bia'));

      // The members of the body:
      expect(reflection.methodsNames, contains('greet'));
      expect(
        TestPersonPC$reflection(person).method('greet')!.invoke([]),
        equals('Hi Bia'),
      );
    });

    test('JSON: entity fields, lists and defaults', () {
      var json = {
        'title': 'Core',
        'leader': {'name': 'Ana', 'age': 40, 'email': 'ana@x.io'},
        'members': [
          {'name': 'Bia', 'age': 20},
        ],
      };

      var team = TestTeamPC$fromJson(json);
      expect(team.title, equals('Core'));
      expect(team.leader, isA<TestPersonPC>());
      expect((
        team.leader.name,
        team.leader.age,
        team.leader.email,
      ), equals(('Ana', 40, 'ana@x.io')));
      expect(team.members, isA<List<TestPersonPC>>());
      expect(team.members.single.name, equals('Bia'));

      // Round trip:
      expect(
        TestTeamPC$fromJson(team.toJsonMap()!).toJsonMap(),
        equals(team.toJsonMap()),
      );

      // The default of an omitted named parameter:
      var person = TestPersonPC$fromJson({'name': 'Caio'});
      expect(person.age, equals(18));
    });

    test('enum: values and the declared field', () {
      var reflection = TestColorPC$reflection();

      expect(reflection.valuesNames, equals(['blue', 'green', 'red']));
      // The field declared by the primary constructor, and the body's getter
      // (an `EnumReflection` lists its fields' names, without accessors):
      expect(reflection.fieldsNames, equals(['hex', 'isRed']));
      expect(TestColorPC$from('green'), equals(TestColorPC.green));
      expect(TestColorPC$from('green')!.hex, equals('#0f0'));
    });
  });
}
