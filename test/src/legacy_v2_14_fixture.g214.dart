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

part of 'legacy_v2_14_fixture.dart';

typedef __TR<T> = TypeReflection<T>;
typedef __TI<T> = TypeInfo<T>;
typedef __PR = ParameterReflection;

mixin __ReflectionMixin {
  static final Version _version = Version.parse('2.14.1');

  Version get reflectionFactoryVersion => _version;

  List<Reflection> siblingsReflection() => _siblingsReflection();
}

Symbol? _getSymbol(String? key) => null;
// ignore: non_constant_identifier_names
TestLegacyUser TestLegacyUser$fromJson(Map<String, Object?> map) =>
    TestLegacyUser$reflection.staticInstance.fromJson(map);
// ignore: non_constant_identifier_names
TestLegacyUser TestLegacyUser$fromJsonEncoded(String jsonEncoded) =>
    TestLegacyUser$reflection.staticInstance.fromJsonEncoded(jsonEncoded);

class TestLegacyUser$reflection extends ClassReflection<TestLegacyUser>
    with __ReflectionMixin {
  static final Expando<TestLegacyUser$reflection> _objectReflections =
      Expando();

  factory TestLegacyUser$reflection([TestLegacyUser? object]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= TestLegacyUser$reflection._(object);
  }

  TestLegacyUser$reflection._([TestLegacyUser? object])
    : super(TestLegacyUser, r'TestLegacyUser', object);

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
  TestLegacyUser$reflection withObject([TestLegacyUser? obj]) =>
      TestLegacyUser$reflection(obj)..setupInternalsWith(this);

  static TestLegacyUser$reflection? _withoutObjectInstance;
  @override
  TestLegacyUser$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static TestLegacyUser$reflection get staticInstance =>
      _withoutObjectInstance ??= TestLegacyUser$reflection._();

  @override
  TestLegacyUser$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    TestLegacyUser$reflection.staticInstance;
  }

  @override
  bool get hasDefaultConstructor => false;
  @override
  TestLegacyUser? createInstanceWithDefaultConstructor() => null;

  @override
  bool get hasEmptyConstructor => true;
  @override
  TestLegacyUser? createInstanceWithEmptyConstructor() =>
      TestLegacyUser.empty();
  @override
  bool get hasNoRequiredArgsConstructor => true;
  @override
  TestLegacyUser? createInstanceWithNoRequiredArgsConstructor() =>
      TestLegacyUser.empty();

  static const List<String> _constructorsNames = const <String>['', 'empty'];

  @override
  List<String> get constructorsNames => _constructorsNames;

  static final Map<String, ConstructorReflection<TestLegacyUser>>
  _constructors = {};

  @override
  ConstructorReflection<TestLegacyUser>? constructor(String constructorName) {
    var c = _constructors[constructorName];
    if (c != null) return c;
    c = _constructorImpl(constructorName);
    if (c == null) return null;
    _constructors[constructorName] = c;
    return c;
  }

  ConstructorReflection<TestLegacyUser>? _constructorImpl(
    String constructorName,
  ) {
    var lc = constructorName.trim().toLowerCase();

    switch (lc) {
      case '':
        return ConstructorReflection<TestLegacyUser>(
          this,
          TestLegacyUser,
          '',
          () => TestLegacyUser.new,
          const <__PR>[
            __PR(__TR.tString, 'email', true, true),
            __PR(__TR.tString, 'pass', false, true),
          ],
          null,
          null,
          null,
          invoker: (a) => TestLegacyUser(a[0] as String?, a[1] as String),
        );
      case 'empty':
        return ConstructorReflection<TestLegacyUser>(
          this,
          TestLegacyUser,
          'empty',
          () => TestLegacyUser.empty,
          null,
          null,
          null,
          null,
          invoker: (a) => TestLegacyUser.empty(),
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
  Object? callMethodToJson([TestLegacyUser? obj]) => null;

  static const List<String> _fieldsNames = const <String>[
    'email',
    'hasEmail',
    'pass',
  ];

  @override
  List<String> get fieldsNames => _fieldsNames;

  static final Map<String, FieldReflection<TestLegacyUser, dynamic>>
  _fieldsNoObject = {};

  final Map<String, FieldReflection<TestLegacyUser, dynamic>> _fieldsObject =
      {};

  @override
  FieldReflection<TestLegacyUser, T>? field<T>(
    String fieldName, [
    TestLegacyUser? obj,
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

  FieldReflection<TestLegacyUser, T>? _fieldNoObjectImpl<T>(String fieldName) {
    final f = _fieldsNoObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestLegacyUser, T>;
    }
    final f2 = _fieldImpl(fieldName, null);
    if (f2 == null) return null;
    _fieldsNoObject[fieldName] = f2;
    return f2 as FieldReflection<TestLegacyUser, T>;
  }

  FieldReflection<TestLegacyUser, T>? _fieldObjectImpl<T>(String fieldName) {
    final f = _fieldsObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestLegacyUser, T>;
    }
    var f2 = _fieldNoObjectImpl<T>(fieldName);
    if (f2 == null) return null;
    f2 = f2.withObject(object!);
    _fieldsObject[fieldName] = f2;
    return f2;
  }

  FieldReflection<TestLegacyUser, dynamic>? _fieldImpl(
    String fieldName,
    TestLegacyUser? obj,
  ) {
    obj ??= object;

    var lc = fieldName.trim().toLowerCase();

    switch (lc) {
      case 'email':
        return FieldReflection<TestLegacyUser, String?>(
          this,
          TestLegacyUser,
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
      case 'pass':
        return FieldReflection<TestLegacyUser, String>(
          this,
          TestLegacyUser,
          __TR.tString,
          'pass',
          false,
          (o) =>
              () => o!.pass,
          (o) =>
              (v) => o!.pass = v,
          obj,
          false,
        );
      case 'hasemail':
        return FieldReflection<TestLegacyUser, bool>(
          this,
          TestLegacyUser,
          __TR.tBool,
          'hasEmail',
          false,
          (o) =>
              () => o!.hasEmail,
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
    TestLegacyUser? obj, {
    bool withHashCode = false,
  }) {
    obj ??= object;
    return <String, dynamic>{
      'email': obj?.email,
      'pass': obj?.pass,
      'hasEmail': obj?.hasEmail,
      if (withHashCode) 'hashCode': obj?.hashCode,
    };
  }

  static const List<String> _staticFieldsNames = const <String>[];

  @override
  List<String> get staticFieldsNames => _staticFieldsNames;

  @override
  StaticFieldReflection<TestLegacyUser, T>? staticField<T>(String fieldName) =>
      null;

  static const List<String> _methodsNames = const <String>['checkPassword'];

  @override
  List<String> get methodsNames => _methodsNames;

  static final Map<String, MethodReflection<TestLegacyUser, dynamic>>
  _methodsNoObject = {};

  final Map<String, MethodReflection<TestLegacyUser, dynamic>> _methodsObject =
      {};

  @override
  MethodReflection<TestLegacyUser, R>? method<R>(
    String methodName, [
    TestLegacyUser? obj,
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

  MethodReflection<TestLegacyUser, R>? _methodNoObjectImpl<R>(
    String methodName,
  ) {
    final m = _methodsNoObject[methodName];
    if (m != null) {
      return m as MethodReflection<TestLegacyUser, R>;
    }
    final m2 = _methodImpl(methodName, null);
    if (m2 == null) return null;
    _methodsNoObject[methodName] = m2;
    return m2 as MethodReflection<TestLegacyUser, R>;
  }

  MethodReflection<TestLegacyUser, R>? _methodObjectImpl<R>(String methodName) {
    final m = _methodsObject[methodName];
    if (m != null) {
      return m as MethodReflection<TestLegacyUser, R>;
    }
    var m2 = _methodNoObjectImpl<R>(methodName);
    if (m2 == null) return null;
    m2 = m2.withObject(object!);
    _methodsObject[methodName] = m2;
    return m2;
  }

  MethodReflection<TestLegacyUser, dynamic>? _methodImpl(
    String methodName,
    TestLegacyUser? obj,
  ) {
    obj ??= object;

    var lc = methodName.trim().toLowerCase();

    switch (lc) {
      case 'checkpassword':
        return MethodReflection<TestLegacyUser, bool>(
          this,
          TestLegacyUser,
          'checkPassword',
          __TR.tBool,
          false,
          (o) => o!.checkPassword,
          obj,
          const <__PR>[__PR(__TR.tString, 'pass', false, true)],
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
  StaticMethodReflection<TestLegacyUser, R>? staticMethod<R>(
    String methodName,
  ) => null;
}

extension TestLegacyUser$reflectionExtension on TestLegacyUser {
  /// Returns a [ClassReflection] for type [TestLegacyUser]. (Generated by [ReflectionFactory])
  ClassReflection<TestLegacyUser> get reflection =>
      TestLegacyUser$reflection(this);

  /// Returns a JSON for type [TestLegacyUser]. (Generated by [ReflectionFactory])
  Object? toJson({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJson(null, null, duplicatedEntitiesAsID);

  /// Returns a JSON [Map] for type [TestLegacyUser]. (Generated by [ReflectionFactory])
  Map<String, dynamic>? toJsonMap({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJsonMap(duplicatedEntitiesAsID: duplicatedEntitiesAsID);

  /// Returns an encoded JSON [String] for type [TestLegacyUser]. (Generated by [ReflectionFactory])
  String toJsonEncoded({
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) => reflection.toJsonEncoded(
    pretty: pretty,
    duplicatedEntitiesAsID: duplicatedEntitiesAsID,
  );

  /// Returns a JSON for type [TestLegacyUser] using the class fields. (Generated by [ReflectionFactory])
  Object? toJsonFromFields({bool duplicatedEntitiesAsID = false}) => reflection
      .toJsonFromFields(duplicatedEntitiesAsID: duplicatedEntitiesAsID);
}

List<Reflection> _listSiblingsReflection() => <Reflection>[
  TestLegacyUser$reflection(),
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
