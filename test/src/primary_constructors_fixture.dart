import 'package:reflection_factory/reflection_factory.dart';

part 'primary_constructors_fixture.reflection.g.dart';

// Primary constructors (Dart 3.14): the fields are declared by the parameters
// of the constructor in the class header (`final` or `var`).

/// Positional parameters only, no body.
@EnableReflection()
class TestPointPC(final int x, final int y);

/// `var` (settable) and `final` fields, a named parameter with a default, a
/// nullable one, and a body with a method and a getter.
@EnableReflection()
class TestPersonPC(var String name, {final int age = 18, var String? email}) {
  String greet() => 'Hi $name';

  bool get isAdult => age >= 18;
}

/// A field of an entity type (with reflection), and a list of them: decoded
/// from JSON through their own reflection.
@EnableReflection()
class TestTeamPC(
  final String title,
  final TestPersonPC leader, {
  final List<TestPersonPC> members = const [],
});

/// An `enum` with a primary constructor.
@EnableReflection()
enum TestColorPC(final String hex) {
  red('#f00'),
  green('#0f0'),
  blue('#00f');

  bool get isRed => this == red;
}
