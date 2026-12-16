import 'package:reflection_factory/reflection_factory.dart';

import 'generic_fields_fixture.dart';

part 'generic_fields_sub_fixture.reflection.g.dart';

// A type argument given in another library: `TestAccountBoxGF extends
// TestBoxGF<TestAccountWithReflection>`, whose library this one doesn't
// import. `TestAccountWithReflection` (and its reflection) can't be named in
// this library's generated part, so the inherited fields stay `dynamic`
// (before, the part didn't compile).

@EnableReflection()
class TestSpecialAccountBoxGF extends TestAccountBoxGF {}
