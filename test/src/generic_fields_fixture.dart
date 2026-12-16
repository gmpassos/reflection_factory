import 'package:reflection_factory/reflection_factory.dart';

import 'instantiate_fixture.dart';

part 'generic_fields_fixture.reflection.g.dart';

// Fields declared with a class type parameter (`T? value`, `List<T> items`)
// and inherited by a class that gives it a type argument: their reflection
// (and so JSON decoding) uses the type argument (`User`, `DateTime`, ...).

@EnableReflection()
class TestMemberGF {
  String name = '';
  int age = 0;
}

@EnableReflection()
enum TestLevelGF { low, high }

/// Settable fields, through setters (no constructor parameters).
@EnableReflection()
class TestBoxGF<T> {
  T? value;
  List<T> items = [];
}

@EnableReflection()
class TestMemberBoxGF extends TestBoxGF<TestMemberGF> {}

/// A type argument with reflection from another library: its reflection is a
/// dependency of this library's reflections (registered with them).
@EnableReflection()
class TestAccountBoxGF extends TestBoxGF<TestAccountWithReflection> {}

@EnableReflection()
class TestDateBoxGF extends TestBoxGF<DateTime> {}

@EnableReflection()
class TestLevelBoxGF extends TestBoxGF<TestLevelGF> {}

@EnableReflection()
class TestIntBoxGF extends TestBoxGF<int> {}

/// Generic itself, passing its own `T` on: an instance can have any type
/// argument, so `T` stays `dynamic` (not its bound).
@EnableReflection()
class TestSubBoxGF<T extends Object> extends TestBoxGF<T> {}

/// Generic itself, but fixing the superclass's type argument: every instance
/// holds `TestMemberGF`s, whatever its own `M`.
@EnableReflection()
class TestMemberTaggedBoxGF<M> extends TestBoxGF<TestMemberGF> {
  M? tag;
}

/// A `late T` (not nullable as declared) given a nullable type argument.
@EnableReflection()
class TestLateBoxGF<T> {
  late T last;
}

/// `last` is `int?`: it can hold `null`.
@EnableReflection()
class TestNullableIntLateBoxGF extends TestLateBoxGF<int?> {}

/// Final fields, through constructor parameters.
@EnableReflection()
class TestPageGF<T> {
  final List<T> items;
  final T? first;

  TestPageGF(this.items, {this.first});
}

@EnableReflection()
class TestMemberPageGF extends TestPageGF<TestMemberGF> {
  TestMemberPageGF(super.items, {super.first});
}
