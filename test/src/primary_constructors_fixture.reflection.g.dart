//
// GENERATED CODE - DO NOT MODIFY BY HAND!
// BUILDER: reflection_factory/2.14.1
// BUILD COMMAND: dart run build_runner build
//

// coverage:ignore-file
// ignore_for_file: unused_element
// ignore_for_file: no_leading_underscores_for_local_identifiers
// ignore_for_file: camel_case_types
// ignore_for_file: camel_case_extensions
// ignore_for_file: deprecated_member_use
// ignore_for_file: deprecated_member_use_from_same_package
// ignore_for_file: unnecessary_const
// ignore_for_file: unnecessary_cast
// ignore_for_file: unnecessary_type_check

part of 'primary_constructors_fixture.dart';

typedef __TR<T> = TypeReflection<T>;
typedef __TI<T> = TypeInfo<T>;
typedef __PR = ParameterReflection;

T __argOr$<T>(Object? a, T d) => ConstructorReflection.argOrDefault<T>(a, d);

mixin __ReflectionMixin {
  static final Version _version = Version.parse('2.14.1');

  Version get reflectionFactoryVersion => _version;

  List<Reflection> siblingsReflection() => _siblingsReflection();
}

Symbol? _getSymbol(String? key) {
  if (key == null) return null;

  switch (key) {
    case r"age":
      return const Symbol(r"age");
    case r"email":
      return const Symbol(r"email");
    case r"members":
      return const Symbol(r"members");
    default:
      return null;
  }
}

// ignore: non_constant_identifier_names
TestColorPC? TestColorPC$from(Object? o) =>
    TestColorPC$reflection.staticInstance.from(o);
// ignore: non_constant_identifier_names
TestPersonPC TestPersonPC$fromJson(Map<String, Object?> map) =>
    TestPersonPC$reflection.staticInstance.fromJson(map);
// ignore: non_constant_identifier_names
TestPersonPC TestPersonPC$fromJsonEncoded(String jsonEncoded) =>
    TestPersonPC$reflection.staticInstance.fromJsonEncoded(jsonEncoded);
// ignore: non_constant_identifier_names
TestPointPC TestPointPC$fromJson(Map<String, Object?> map) =>
    TestPointPC$reflection.staticInstance.fromJson(map);
// ignore: non_constant_identifier_names
TestPointPC TestPointPC$fromJsonEncoded(String jsonEncoded) =>
    TestPointPC$reflection.staticInstance.fromJsonEncoded(jsonEncoded);
// ignore: non_constant_identifier_names
TestTeamPC TestTeamPC$fromJson(Map<String, Object?> map) =>
    TestTeamPC$reflection.staticInstance.fromJson(map);
// ignore: non_constant_identifier_names
TestTeamPC TestTeamPC$fromJsonEncoded(String jsonEncoded) =>
    TestTeamPC$reflection.staticInstance.fromJsonEncoded(jsonEncoded);

class TestColorPC$reflection extends EnumReflection<TestColorPC>
    with __ReflectionMixin {
  static final Expando<TestColorPC$reflection> _objectReflections = Expando();

  factory TestColorPC$reflection([TestColorPC? object]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= TestColorPC$reflection._(object);
  }

  TestColorPC$reflection._([TestColorPC? object])
    : super(TestColorPC, r'TestColorPC', object);

  static bool _registered = false;
  @override
  void register() {
    if (!_registered) {
      _registered = true;
      super.register();
      _registerSiblingsReflection();
    }
  }

  @override
  Version get languageVersion => Version.parse('3.14.0');

  @override
  TestColorPC$reflection withObject([TestColorPC? obj]) =>
      TestColorPC$reflection(obj);

  static TestColorPC$reflection? _withoutObjectInstance;
  @override
  TestColorPC$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static TestColorPC$reflection get staticInstance =>
      _withoutObjectInstance ??= TestColorPC$reflection._();

  @override
  TestColorPC$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    TestColorPC$reflection.staticInstance;
  }

  static const List<Object> _classAnnotations = <Object>[];

  @override
  List<Object> get classAnnotations => _classAnnotations;

  static const List<String> _staticFieldsNames = const <String>[
    'blue',
    'green',
    'red',
  ];

  @override
  List<String> get staticFieldsNames => _staticFieldsNames;

  static const Map<String, TestColorPC> _valuesByName =
      const <String, TestColorPC>{
        'blue': TestColorPC.blue,
        'green': TestColorPC.green,
        'red': TestColorPC.red,
      };

  @override
  Map<String, TestColorPC> get valuesByName => _valuesByName;
  @override
  List<TestColorPC> get values => TestColorPC.values;

  static const List<String> _fieldsNames = const <String>['hex', 'isRed'];

  @override
  List<String> get fieldsNames => _fieldsNames;
}

class TestPersonPC$reflection extends ClassReflection<TestPersonPC>
    with __ReflectionMixin {
  static final Expando<TestPersonPC$reflection> _objectReflections = Expando();

  factory TestPersonPC$reflection([TestPersonPC? object]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= TestPersonPC$reflection._(object);
  }

  TestPersonPC$reflection._([TestPersonPC? object])
    : super(TestPersonPC, r'TestPersonPC', object);

  static bool _registered = false;
  @override
  void register() {
    if (!_registered) {
      _registered = true;
      super.register();
      _registerSiblingsReflection();
    }
  }

  @override
  Version get languageVersion => Version.parse('3.14.0');

  @override
  TestPersonPC$reflection withObject([TestPersonPC? obj]) =>
      TestPersonPC$reflection(obj)..setupInternalsWith(this);

  static TestPersonPC$reflection? _withoutObjectInstance;
  @override
  TestPersonPC$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static TestPersonPC$reflection get staticInstance =>
      _withoutObjectInstance ??= TestPersonPC$reflection._();

  @override
  TestPersonPC$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    TestPersonPC$reflection.staticInstance;
  }

  @override
  bool get hasDefaultConstructor => false;
  @override
  TestPersonPC? createInstanceWithDefaultConstructor() => null;

  @override
  bool get hasEmptyConstructor => false;
  @override
  TestPersonPC? createInstanceWithEmptyConstructor() => null;
  @override
  bool get hasNoRequiredArgsConstructor => false;
  @override
  TestPersonPC? createInstanceWithNoRequiredArgsConstructor() => null;

  static const List<String> _constructorsNames = const <String>[''];

  @override
  List<String> get constructorsNames => _constructorsNames;

  static final Map<String, ConstructorReflection<TestPersonPC>> _constructors =
      {};

  @override
  ConstructorReflection<TestPersonPC>? constructor(String constructorName) {
    var c = _constructors[constructorName];
    if (c != null) return c;
    c = _constructorImpl(constructorName);
    if (c == null) return null;
    _constructors[constructorName] = c;
    return c;
  }

  ConstructorReflection<TestPersonPC>? _constructorImpl(
    String constructorName,
  ) {
    var lc = constructorName.trim().toLowerCase();

    switch (lc) {
      case '':
        return ConstructorReflection<TestPersonPC>(
          this,
          TestPersonPC,
          '',
          () => TestPersonPC.new,
          const <__PR>[__PR(__TR.tString, 'name', false, true)],
          null,
          const <String, __PR>{
            'age': __PR(__TR.tInt, 'age', false, false, 18),
            'email': __PR(__TR.tString, 'email', true, false),
          },
          null,
          invoker: (a) => TestPersonPC(
            a[0] as String,
            age: __argOr$<int>(a[1], 18),
            email: __argOr$<String?>(a[2], null),
          ),
        );
      default:
        return null;
    }
  }

  static const List<Object> _classAnnotations = <Object>[];

  @override
  List<Object> get classAnnotations => _classAnnotations;

  static const List<Type> _supperTypes = const <Type>[];

  @override
  List<Type> get supperTypes => _supperTypes;

  @override
  bool get hasMethodToJson => false;

  @override
  Object? callMethodToJson([TestPersonPC? obj]) => null;

  static const List<String> _fieldsNames = const <String>[
    'age',
    'email',
    'isAdult',
    'name',
  ];

  @override
  List<String> get fieldsNames => _fieldsNames;

  static final Map<String, FieldReflection<TestPersonPC, dynamic>>
  _fieldsNoObject = {};

  final Map<String, FieldReflection<TestPersonPC, dynamic>> _fieldsObject = {};

  @override
  FieldReflection<TestPersonPC, T>? field<T>(
    String fieldName, [
    TestPersonPC? obj,
  ]) {
    if (obj == null) {
      if (object != null) {
        return _fieldObjectImpl<T>(fieldName);
      } else {
        return _fieldNoObjectImpl<T>(fieldName);
      }
    } else if (identical(obj, object)) {
      return _fieldObjectImpl<T>(fieldName);
    }
    return _fieldNoObjectImpl<T>(fieldName)?.withObject(obj);
  }

  FieldReflection<TestPersonPC, T>? _fieldNoObjectImpl<T>(String fieldName) {
    final f = _fieldsNoObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestPersonPC, T>;
    }
    final f2 = _fieldImpl(fieldName, null);
    if (f2 == null) return null;
    _fieldsNoObject[fieldName] = f2;
    return f2 as FieldReflection<TestPersonPC, T>;
  }

  FieldReflection<TestPersonPC, T>? _fieldObjectImpl<T>(String fieldName) {
    final f = _fieldsObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestPersonPC, T>;
    }
    var f2 = _fieldNoObjectImpl<T>(fieldName);
    if (f2 == null) return null;
    f2 = f2.withObject(object!);
    _fieldsObject[fieldName] = f2;
    return f2;
  }

  FieldReflection<TestPersonPC, dynamic>? _fieldImpl(
    String fieldName,
    TestPersonPC? obj,
  ) {
    obj ??= object;

    var lc = fieldName.trim().toLowerCase();

    switch (lc) {
      case 'name':
        return FieldReflection<TestPersonPC, String>(
          this,
          TestPersonPC,
          __TR.tString,
          'name',
          false,
          (o) =>
              () => o!.name,
          (o) =>
              (v) => o!.name = v,
          obj,
          false,
        );
      case 'age':
        return FieldReflection<TestPersonPC, int>(
          this,
          TestPersonPC,
          __TR.tInt,
          'age',
          false,
          (o) =>
              () => o!.age,
          null,
          obj,
          true,
        );
      case 'email':
        return FieldReflection<TestPersonPC, String?>(
          this,
          TestPersonPC,
          __TR.tString,
          'email',
          true,
          (o) =>
              () => o!.email,
          (o) =>
              (v) => o!.email = v,
          obj,
          false,
        );
      case 'isadult':
        return FieldReflection<TestPersonPC, bool>(
          this,
          TestPersonPC,
          __TR.tBool,
          'isAdult',
          false,
          (o) =>
              () => o!.isAdult,
          null,
          obj,
          false,
        );
      default:
        return null;
    }
  }

  @override
  Map<String, dynamic> getFieldsValues(
    TestPersonPC? obj, {
    bool withHashCode = false,
  }) {
    obj ??= object;
    return <String, dynamic>{
      'name': obj?.name,
      'age': obj?.age,
      'email': obj?.email,
      'isAdult': obj?.isAdult,
      if (withHashCode) 'hashCode': obj?.hashCode,
    };
  }

  static const List<String> _staticFieldsNames = const <String>[];

  @override
  List<String> get staticFieldsNames => _staticFieldsNames;

  @override
  StaticFieldReflection<TestPersonPC, T>? staticField<T>(String fieldName) =>
      null;

  static const List<String> _methodsNames = const <String>['greet'];

  @override
  List<String> get methodsNames => _methodsNames;

  static final Map<String, MethodReflection<TestPersonPC, dynamic>>
  _methodsNoObject = {};

  final Map<String, MethodReflection<TestPersonPC, dynamic>> _methodsObject =
      {};

  @override
  MethodReflection<TestPersonPC, R>? method<R>(
    String methodName, [
    TestPersonPC? obj,
  ]) {
    if (obj == null) {
      if (object != null) {
        return _methodObjectImpl<R>(methodName);
      } else {
        return _methodNoObjectImpl<R>(methodName);
      }
    } else if (identical(obj, object)) {
      return _methodObjectImpl<R>(methodName);
    }
    return _methodNoObjectImpl<R>(methodName)?.withObject(obj);
  }

  MethodReflection<TestPersonPC, R>? _methodNoObjectImpl<R>(String methodName) {
    final m = _methodsNoObject[methodName];
    if (m != null) {
      return m as MethodReflection<TestPersonPC, R>;
    }
    final m2 = _methodImpl(methodName, null);
    if (m2 == null) return null;
    _methodsNoObject[methodName] = m2;
    return m2 as MethodReflection<TestPersonPC, R>;
  }

  MethodReflection<TestPersonPC, R>? _methodObjectImpl<R>(String methodName) {
    final m = _methodsObject[methodName];
    if (m != null) {
      return m as MethodReflection<TestPersonPC, R>;
    }
    var m2 = _methodNoObjectImpl<R>(methodName);
    if (m2 == null) return null;
    m2 = m2.withObject(object!);
    _methodsObject[methodName] = m2;
    return m2;
  }

  MethodReflection<TestPersonPC, dynamic>? _methodImpl(
    String methodName,
    TestPersonPC? obj,
  ) {
    obj ??= object;

    var lc = methodName.trim().toLowerCase();

    switch (lc) {
      case 'greet':
        return MethodReflection<TestPersonPC, String>(
          this,
          TestPersonPC,
          'greet',
          __TR.tString,
          false,
          (o) => o!.greet,
          obj,
          null,
          null,
          null,
          null,
        );
      default:
        return null;
    }
  }

  static const List<String> _staticMethodsNames = const <String>[];

  @override
  List<String> get staticMethodsNames => _staticMethodsNames;

  @override
  StaticMethodReflection<TestPersonPC, R>? staticMethod<R>(String methodName) =>
      null;
}

class TestPointPC$reflection extends ClassReflection<TestPointPC>
    with __ReflectionMixin {
  static final Expando<TestPointPC$reflection> _objectReflections = Expando();

  factory TestPointPC$reflection([TestPointPC? object]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= TestPointPC$reflection._(object);
  }

  TestPointPC$reflection._([TestPointPC? object])
    : super(TestPointPC, r'TestPointPC', object);

  static bool _registered = false;
  @override
  void register() {
    if (!_registered) {
      _registered = true;
      super.register();
      _registerSiblingsReflection();
    }
  }

  @override
  Version get languageVersion => Version.parse('3.14.0');

  @override
  TestPointPC$reflection withObject([TestPointPC? obj]) =>
      TestPointPC$reflection(obj)..setupInternalsWith(this);

  static TestPointPC$reflection? _withoutObjectInstance;
  @override
  TestPointPC$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static TestPointPC$reflection get staticInstance =>
      _withoutObjectInstance ??= TestPointPC$reflection._();

  @override
  TestPointPC$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    TestPointPC$reflection.staticInstance;
  }

  @override
  bool get hasDefaultConstructor => false;
  @override
  TestPointPC? createInstanceWithDefaultConstructor() => null;

  @override
  bool get hasEmptyConstructor => false;
  @override
  TestPointPC? createInstanceWithEmptyConstructor() => null;
  @override
  bool get hasNoRequiredArgsConstructor => false;
  @override
  TestPointPC? createInstanceWithNoRequiredArgsConstructor() => null;

  static const List<String> _constructorsNames = const <String>[''];

  @override
  List<String> get constructorsNames => _constructorsNames;

  static final Map<String, ConstructorReflection<TestPointPC>> _constructors =
      {};

  @override
  ConstructorReflection<TestPointPC>? constructor(String constructorName) {
    var c = _constructors[constructorName];
    if (c != null) return c;
    c = _constructorImpl(constructorName);
    if (c == null) return null;
    _constructors[constructorName] = c;
    return c;
  }

  ConstructorReflection<TestPointPC>? _constructorImpl(String constructorName) {
    var lc = constructorName.trim().toLowerCase();

    switch (lc) {
      case '':
        return ConstructorReflection<TestPointPC>(
          this,
          TestPointPC,
          '',
          () => TestPointPC.new,
          const <__PR>[
            __PR(__TR.tInt, 'x', false, true),
            __PR(__TR.tInt, 'y', false, true),
          ],
          null,
          null,
          null,
          invoker: (a) => TestPointPC(a[0] as int, a[1] as int),
        );
      default:
        return null;
    }
  }

  static const List<Object> _classAnnotations = <Object>[];

  @override
  List<Object> get classAnnotations => _classAnnotations;

  static const List<Type> _supperTypes = const <Type>[];

  @override
  List<Type> get supperTypes => _supperTypes;

  @override
  bool get hasMethodToJson => false;

  @override
  Object? callMethodToJson([TestPointPC? obj]) => null;

  static const List<String> _fieldsNames = const <String>['x', 'y'];

  @override
  List<String> get fieldsNames => _fieldsNames;

  static final Map<String, FieldReflection<TestPointPC, dynamic>>
  _fieldsNoObject = {};

  final Map<String, FieldReflection<TestPointPC, dynamic>> _fieldsObject = {};

  @override
  FieldReflection<TestPointPC, T>? field<T>(
    String fieldName, [
    TestPointPC? obj,
  ]) {
    if (obj == null) {
      if (object != null) {
        return _fieldObjectImpl<T>(fieldName);
      } else {
        return _fieldNoObjectImpl<T>(fieldName);
      }
    } else if (identical(obj, object)) {
      return _fieldObjectImpl<T>(fieldName);
    }
    return _fieldNoObjectImpl<T>(fieldName)?.withObject(obj);
  }

  FieldReflection<TestPointPC, T>? _fieldNoObjectImpl<T>(String fieldName) {
    final f = _fieldsNoObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestPointPC, T>;
    }
    final f2 = _fieldImpl(fieldName, null);
    if (f2 == null) return null;
    _fieldsNoObject[fieldName] = f2;
    return f2 as FieldReflection<TestPointPC, T>;
  }

  FieldReflection<TestPointPC, T>? _fieldObjectImpl<T>(String fieldName) {
    final f = _fieldsObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestPointPC, T>;
    }
    var f2 = _fieldNoObjectImpl<T>(fieldName);
    if (f2 == null) return null;
    f2 = f2.withObject(object!);
    _fieldsObject[fieldName] = f2;
    return f2;
  }

  FieldReflection<TestPointPC, dynamic>? _fieldImpl(
    String fieldName,
    TestPointPC? obj,
  ) {
    obj ??= object;

    var lc = fieldName.trim().toLowerCase();

    switch (lc) {
      case 'x':
        return FieldReflection<TestPointPC, int>(
          this,
          TestPointPC,
          __TR.tInt,
          'x',
          false,
          (o) =>
              () => o!.x,
          null,
          obj,
          true,
        );
      case 'y':
        return FieldReflection<TestPointPC, int>(
          this,
          TestPointPC,
          __TR.tInt,
          'y',
          false,
          (o) =>
              () => o!.y,
          null,
          obj,
          true,
        );
      default:
        return null;
    }
  }

  @override
  Map<String, dynamic> getFieldsValues(
    TestPointPC? obj, {
    bool withHashCode = false,
  }) {
    obj ??= object;
    return <String, dynamic>{
      'x': obj?.x,
      'y': obj?.y,
      if (withHashCode) 'hashCode': obj?.hashCode,
    };
  }

  static const List<String> _staticFieldsNames = const <String>[];

  @override
  List<String> get staticFieldsNames => _staticFieldsNames;

  @override
  StaticFieldReflection<TestPointPC, T>? staticField<T>(String fieldName) =>
      null;

  static const List<String> _methodsNames = const <String>[];

  @override
  List<String> get methodsNames => _methodsNames;

  @override
  MethodReflection<TestPointPC, R>? method<R>(
    String methodName, [
    TestPointPC? obj,
  ]) => null;
  static const List<String> _staticMethodsNames = const <String>[];

  @override
  List<String> get staticMethodsNames => _staticMethodsNames;

  @override
  StaticMethodReflection<TestPointPC, R>? staticMethod<R>(String methodName) =>
      null;
}

class TestTeamPC$reflection extends ClassReflection<TestTeamPC>
    with __ReflectionMixin {
  static final Expando<TestTeamPC$reflection> _objectReflections = Expando();

  factory TestTeamPC$reflection([TestTeamPC? object]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= TestTeamPC$reflection._(object);
  }

  TestTeamPC$reflection._([TestTeamPC? object])
    : super(TestTeamPC, r'TestTeamPC', object);

  static bool _registered = false;
  @override
  void register() {
    if (!_registered) {
      _registered = true;
      super.register();
      _registerSiblingsReflection();
    }
  }

  @override
  Version get languageVersion => Version.parse('3.14.0');

  @override
  TestTeamPC$reflection withObject([TestTeamPC? obj]) =>
      TestTeamPC$reflection(obj)..setupInternalsWith(this);

  static TestTeamPC$reflection? _withoutObjectInstance;
  @override
  TestTeamPC$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static TestTeamPC$reflection get staticInstance =>
      _withoutObjectInstance ??= TestTeamPC$reflection._();

  @override
  TestTeamPC$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    TestTeamPC$reflection.staticInstance;
  }

  @override
  bool get hasDefaultConstructor => false;
  @override
  TestTeamPC? createInstanceWithDefaultConstructor() => null;

  @override
  bool get hasEmptyConstructor => false;
  @override
  TestTeamPC? createInstanceWithEmptyConstructor() => null;
  @override
  bool get hasNoRequiredArgsConstructor => false;
  @override
  TestTeamPC? createInstanceWithNoRequiredArgsConstructor() => null;

  static const List<String> _constructorsNames = const <String>[''];

  @override
  List<String> get constructorsNames => _constructorsNames;

  static final Map<String, ConstructorReflection<TestTeamPC>> _constructors =
      {};

  @override
  ConstructorReflection<TestTeamPC>? constructor(String constructorName) {
    var c = _constructors[constructorName];
    if (c != null) return c;
    c = _constructorImpl(constructorName);
    if (c == null) return null;
    _constructors[constructorName] = c;
    return c;
  }

  ConstructorReflection<TestTeamPC>? _constructorImpl(String constructorName) {
    var lc = constructorName.trim().toLowerCase();

    switch (lc) {
      case '':
        return ConstructorReflection<TestTeamPC>(
          this,
          TestTeamPC,
          '',
          () => TestTeamPC.new,
          const <__PR>[
            __PR(__TR.tString, 'title', false, true),
            __PR(__TR<TestPersonPC>(TestPersonPC), 'leader', false, true),
          ],
          null,
          const <String, __PR>{
            'members': __PR(
              __TR<List<TestPersonPC>>(List, <__TR>[
                __TR<TestPersonPC>(TestPersonPC),
              ]),
              'members',
              false,
              false,
              const [],
            ),
          },
          null,
          invoker: (a) => TestTeamPC(
            a[0] as String,
            a[1] as TestPersonPC,
            members: __argOr$<List<TestPersonPC>>(a[2], const []),
          ),
        );
      default:
        return null;
    }
  }

  static const List<Object> _classAnnotations = <Object>[];

  @override
  List<Object> get classAnnotations => _classAnnotations;

  static const List<Type> _supperTypes = const <Type>[];

  @override
  List<Type> get supperTypes => _supperTypes;

  @override
  bool get hasMethodToJson => false;

  @override
  Object? callMethodToJson([TestTeamPC? obj]) => null;

  static const List<String> _fieldsNames = const <String>[
    'leader',
    'members',
    'title',
  ];

  @override
  List<String> get fieldsNames => _fieldsNames;

  static final Map<String, FieldReflection<TestTeamPC, dynamic>>
  _fieldsNoObject = {};

  final Map<String, FieldReflection<TestTeamPC, dynamic>> _fieldsObject = {};

  @override
  FieldReflection<TestTeamPC, T>? field<T>(
    String fieldName, [
    TestTeamPC? obj,
  ]) {
    if (obj == null) {
      if (object != null) {
        return _fieldObjectImpl<T>(fieldName);
      } else {
        return _fieldNoObjectImpl<T>(fieldName);
      }
    } else if (identical(obj, object)) {
      return _fieldObjectImpl<T>(fieldName);
    }
    return _fieldNoObjectImpl<T>(fieldName)?.withObject(obj);
  }

  FieldReflection<TestTeamPC, T>? _fieldNoObjectImpl<T>(String fieldName) {
    final f = _fieldsNoObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestTeamPC, T>;
    }
    final f2 = _fieldImpl(fieldName, null);
    if (f2 == null) return null;
    _fieldsNoObject[fieldName] = f2;
    return f2 as FieldReflection<TestTeamPC, T>;
  }

  FieldReflection<TestTeamPC, T>? _fieldObjectImpl<T>(String fieldName) {
    final f = _fieldsObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestTeamPC, T>;
    }
    var f2 = _fieldNoObjectImpl<T>(fieldName);
    if (f2 == null) return null;
    f2 = f2.withObject(object!);
    _fieldsObject[fieldName] = f2;
    return f2;
  }

  FieldReflection<TestTeamPC, dynamic>? _fieldImpl(
    String fieldName,
    TestTeamPC? obj,
  ) {
    obj ??= object;

    var lc = fieldName.trim().toLowerCase();

    switch (lc) {
      case 'title':
        return FieldReflection<TestTeamPC, String>(
          this,
          TestTeamPC,
          __TR.tString,
          'title',
          false,
          (o) =>
              () => o!.title,
          null,
          obj,
          true,
        );
      case 'leader':
        return FieldReflection<TestTeamPC, TestPersonPC>(
          this,
          TestTeamPC,
          const __TR<TestPersonPC>(TestPersonPC),
          'leader',
          false,
          (o) =>
              () => o!.leader,
          null,
          obj,
          true,
        );
      case 'members':
        return FieldReflection<TestTeamPC, List<TestPersonPC>>(
          this,
          TestTeamPC,
          const __TR<List<TestPersonPC>>(List, <__TR>[
            __TR<TestPersonPC>(TestPersonPC),
          ]),
          'members',
          false,
          (o) =>
              () => o!.members,
          null,
          obj,
          true,
        );
      default:
        return null;
    }
  }

  @override
  Map<String, dynamic> getFieldsValues(
    TestTeamPC? obj, {
    bool withHashCode = false,
  }) {
    obj ??= object;
    return <String, dynamic>{
      'title': obj?.title,
      'leader': obj?.leader,
      'members': obj?.members,
      if (withHashCode) 'hashCode': obj?.hashCode,
    };
  }

  static const List<String> _staticFieldsNames = const <String>[];

  @override
  List<String> get staticFieldsNames => _staticFieldsNames;

  @override
  StaticFieldReflection<TestTeamPC, T>? staticField<T>(String fieldName) =>
      null;

  static const List<String> _methodsNames = const <String>[];

  @override
  List<String> get methodsNames => _methodsNames;

  @override
  MethodReflection<TestTeamPC, R>? method<R>(
    String methodName, [
    TestTeamPC? obj,
  ]) => null;
  static const List<String> _staticMethodsNames = const <String>[];

  @override
  List<String> get staticMethodsNames => _staticMethodsNames;

  @override
  StaticMethodReflection<TestTeamPC, R>? staticMethod<R>(String methodName) =>
      null;
}

extension TestColorPC$reflectionExtension on TestColorPC {
  /// Returns a [EnumReflection] for type [TestColorPC]. (Generated by [ReflectionFactory])
  EnumReflection<TestColorPC> get reflection => TestColorPC$reflection(this);

  /// Returns the name of the [TestColorPC] instance. (Generated by [ReflectionFactory])
  String get enumName => TestColorPC$reflection(this).name()!;

  /// Returns a JSON for type [TestColorPC]. (Generated by [ReflectionFactory])
  String? toJson() => reflection.toJson();

  /// Returns a JSON [Map] for type [TestColorPC]. (Generated by [ReflectionFactory])
  Map<String, Object>? toJsonMap() => reflection.toJsonMap();

  /// Returns an encoded JSON [String] for type [TestColorPC]. (Generated by [ReflectionFactory])
  String toJsonEncoded({bool pretty = false}) =>
      reflection.toJsonEncoded(pretty: pretty);
}

extension TestPersonPC$reflectionExtension on TestPersonPC {
  /// Returns a [ClassReflection] for type [TestPersonPC]. (Generated by [ReflectionFactory])
  ClassReflection<TestPersonPC> get reflection => TestPersonPC$reflection(this);

  /// Returns a JSON for type [TestPersonPC]. (Generated by [ReflectionFactory])
  Object? toJson({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJson(null, null, duplicatedEntitiesAsID);

  /// Returns a JSON [Map] for type [TestPersonPC]. (Generated by [ReflectionFactory])
  Map<String, dynamic>? toJsonMap({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJsonMap(duplicatedEntitiesAsID: duplicatedEntitiesAsID);

  /// Returns an encoded JSON [String] for type [TestPersonPC]. (Generated by [ReflectionFactory])
  String toJsonEncoded({
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) => reflection.toJsonEncoded(
    pretty: pretty,
    duplicatedEntitiesAsID: duplicatedEntitiesAsID,
  );

  /// Returns a JSON for type [TestPersonPC] using the class fields. (Generated by [ReflectionFactory])
  Object? toJsonFromFields({bool duplicatedEntitiesAsID = false}) => reflection
      .toJsonFromFields(duplicatedEntitiesAsID: duplicatedEntitiesAsID);
}

extension TestPointPC$reflectionExtension on TestPointPC {
  /// Returns a [ClassReflection] for type [TestPointPC]. (Generated by [ReflectionFactory])
  ClassReflection<TestPointPC> get reflection => TestPointPC$reflection(this);

  /// Returns a JSON for type [TestPointPC]. (Generated by [ReflectionFactory])
  Object? toJson({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJson(null, null, duplicatedEntitiesAsID);

  /// Returns a JSON [Map] for type [TestPointPC]. (Generated by [ReflectionFactory])
  Map<String, dynamic>? toJsonMap({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJsonMap(duplicatedEntitiesAsID: duplicatedEntitiesAsID);

  /// Returns an encoded JSON [String] for type [TestPointPC]. (Generated by [ReflectionFactory])
  String toJsonEncoded({
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) => reflection.toJsonEncoded(
    pretty: pretty,
    duplicatedEntitiesAsID: duplicatedEntitiesAsID,
  );

  /// Returns a JSON for type [TestPointPC] using the class fields. (Generated by [ReflectionFactory])
  Object? toJsonFromFields({bool duplicatedEntitiesAsID = false}) => reflection
      .toJsonFromFields(duplicatedEntitiesAsID: duplicatedEntitiesAsID);
}

extension TestTeamPC$reflectionExtension on TestTeamPC {
  /// Returns a [ClassReflection] for type [TestTeamPC]. (Generated by [ReflectionFactory])
  ClassReflection<TestTeamPC> get reflection => TestTeamPC$reflection(this);

  /// Returns a JSON for type [TestTeamPC]. (Generated by [ReflectionFactory])
  Object? toJson({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJson(null, null, duplicatedEntitiesAsID);

  /// Returns a JSON [Map] for type [TestTeamPC]. (Generated by [ReflectionFactory])
  Map<String, dynamic>? toJsonMap({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJsonMap(duplicatedEntitiesAsID: duplicatedEntitiesAsID);

  /// Returns an encoded JSON [String] for type [TestTeamPC]. (Generated by [ReflectionFactory])
  String toJsonEncoded({
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) => reflection.toJsonEncoded(
    pretty: pretty,
    duplicatedEntitiesAsID: duplicatedEntitiesAsID,
  );

  /// Returns a JSON for type [TestTeamPC] using the class fields. (Generated by [ReflectionFactory])
  Object? toJsonFromFields({bool duplicatedEntitiesAsID = false}) => reflection
      .toJsonFromFields(duplicatedEntitiesAsID: duplicatedEntitiesAsID);
}

List<Reflection> _listSiblingsReflection() => <Reflection>[
  TestColorPC$reflection(),
  TestPersonPC$reflection(),
  TestPointPC$reflection(),
  TestTeamPC$reflection(),
];

List<Reflection>? _siblingsReflectionList;
List<Reflection> _siblingsReflection() => _siblingsReflectionList ??=
    List<Reflection>.unmodifiable(_listSiblingsReflection());

bool _registerSiblingsReflectionCalled = false;
void _registerSiblingsReflection() {
  if (_registerSiblingsReflectionCalled) return;
  _registerSiblingsReflectionCalled = true;
  var length = _listSiblingsReflection().length;
  assert(length > 0);
}
