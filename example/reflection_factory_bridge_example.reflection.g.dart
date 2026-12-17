//
// GENERATED CODE - DO NOT MODIFY BY HAND!
// BUILDER: reflection_factory/2.15.0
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

part of 'reflection_factory_bridge_example.dart';

typedef __TR<T> = TypeReflection<T>;
typedef __TI<T> = TypeInfo<T>;
typedef __PR = ParameterReflection;

mixin __ReflectionMixin {
  static final Version _version = Version.parse('2.15.0');

  Version get reflectionFactoryVersion => _version;

  List<Reflection> siblingsReflection() => _siblingsReflection();
}

abstract class __ClassReflectionBase<O> extends ClassReflection<O>
    with __ReflectionMixin {
  __ClassReflectionBase(super.classType, super.className, [super.object]);
}

Symbol? _getSymbol(String? key) => null;
// ignore: non_constant_identifier_names
User User$fromJson(Map<String, Object?> map) =>
    User$reflection.staticInstance.fromJson(map);
// ignore: non_constant_identifier_names
User User$fromJsonEncoded(String jsonEncoded) =>
    User$reflection.staticInstance.fromJsonEncoded(jsonEncoded);

class User$reflection extends __ClassReflectionBase<User> {
  static final Expando<User$reflection> _objectReflections = Expando();

  factory User$reflection([User? object]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= User$reflection._(object);
  }

  User$reflection._([User? object]) : super(User, r'User', object);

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
  User$reflection withObject([User? obj]) =>
      User$reflection(obj)..setupInternalsWith(this);

  static User$reflection? _withoutObjectInstance;
  @override
  User$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static User$reflection get staticInstance =>
      _withoutObjectInstance ??= User$reflection._();

  @override
  User$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    User$reflection.staticInstance;
  }

  @override
  bool get hasDefaultConstructor => false;
  @override
  User? createInstanceWithDefaultConstructor() => null;

  @override
  bool get hasEmptyConstructor => true;
  @override
  User? createInstanceWithEmptyConstructor() => User.empty();
  @override
  bool get hasNoRequiredArgsConstructor => true;
  @override
  User? createInstanceWithNoRequiredArgsConstructor() => User.empty();

  static const List<String> _constructorsNames = const <String>['', 'empty'];

  @override
  List<String> get constructorsNames => _constructorsNames;

  @override
  ConstructorReflection<User>? constructorImpl(String constructorName) {
    var lc = constructorName.trim().toLowerCase();

    switch (lc) {
      case '':
        return ConstructorReflection<User>(
          this,
          User,
          '',
          () => User.new,
          const <__PR>[
            __PR(__TR.tString, 'email', true, true),
            __PR(__TR.tString, 'pass', false, true),
          ],
          null,
          null,
          null,
          invoker: (a) => User(a[0] as String?, a[1] as String),
        );
      case 'empty':
        return ConstructorReflection<User>(
          this,
          User,
          'empty',
          () => User.empty,
          null,
          null,
          null,
          null,
          invoker: (a) => User.empty(),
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
  Object? callMethodToJson([User? obj]) => null;

  static const List<String> _fieldsNames = const <String>[
    'email',
    'hasEmail',
    'pass',
  ];

  @override
  List<String> get fieldsNames => _fieldsNames;

  @override
  FieldReflection<User, dynamic>? fieldImpl(String fieldName, User? obj) {
    obj ??= object;

    var lc = fieldName.trim().toLowerCase();

    switch (lc) {
      case 'email':
        return FieldReflection<User, String?>.indexed(
          this,
          User,
          __TR.tString,
          'email',
          true,
          0,
          _getFieldValue,
          _setFieldValue,
          obj,
          false,
        );
      case 'pass':
        return FieldReflection<User, String>.indexed(
          this,
          User,
          __TR.tString,
          'pass',
          false,
          1,
          _getFieldValue,
          _setFieldValue,
          obj,
          false,
        );
      case 'hasemail':
        return FieldReflection<User, bool>.indexed(
          this,
          User,
          __TR.tBool,
          'hasEmail',
          false,
          2,
          _getFieldValue,
          null,
          obj,
          false,
        );
      default:
        return null;
    }
  }

  static Object? _getFieldValue(User __o, int __i) => switch (__i) {
    0 => __o.email,
    1 => __o.pass,
    2 => __o.hasEmail,
    _ => null,
  };

  static void _setFieldValue(User __o, int __i, Object? __v) {
    switch (__i) {
      case 0:
        __o.email = __v as String?;
      case 1:
        __o.pass = __v as String;
    }
  }

  @override
  Map<String, dynamic> getFieldsValues(User? obj, {bool withHashCode = false}) {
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
  StaticFieldReflection<User, T>? staticField<T>(String fieldName) => null;

  static const List<String> _methodsNames = const <String>['checkPassword'];

  @override
  List<String> get methodsNames => _methodsNames;

  @override
  MethodReflection<User, dynamic>? methodImpl(String methodName, User? obj) {
    obj ??= object;

    var lc = methodName.trim().toLowerCase();

    switch (lc) {
      case 'checkpassword':
        return MethodReflection<User, bool>(
          this,
          User,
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
  StaticMethodReflection<User, R>? staticMethod<R>(String methodName) => null;
}

extension User$reflectionExtension on User {
  /// Returns a [ClassReflection] for type [User]. (Generated by [ReflectionFactory])
  ClassReflection<User> get reflection => User$reflection(this);

  /// Returns a JSON for type [User]. (Generated by [ReflectionFactory])
  Object? toJson({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJson(null, null, duplicatedEntitiesAsID);

  /// Returns a JSON [Map] for type [User]. (Generated by [ReflectionFactory])
  Map<String, dynamic>? toJsonMap({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJsonMap(duplicatedEntitiesAsID: duplicatedEntitiesAsID);

  /// Returns an encoded JSON [String] for type [User]. (Generated by [ReflectionFactory])
  String toJsonEncoded({
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) => reflection.toJsonEncoded(
    pretty: pretty,
    duplicatedEntitiesAsID: duplicatedEntitiesAsID,
  );

  /// Returns a JSON for type [User] using the class fields. (Generated by [ReflectionFactory])
  Object? toJsonFromFields({bool duplicatedEntitiesAsID = false}) => reflection
      .toJsonFromFields(duplicatedEntitiesAsID: duplicatedEntitiesAsID);
}

extension UserReflectionBridge$reflectionExtension on UserReflectionBridge {
  /// Returns a [ClassReflection] for type [T] or [obj]. (Generated by [ReflectionFactory])
  ClassReflection<T> reflection<T>([T? obj]) {
    switch (T) {
      case const (User):
        return User$reflection(obj as User?) as ClassReflection<T>;
      default:
        throw UnsupportedError('<$runtimeType> No reflection for Type: $T');
    }
  }
}

List<Reflection> _listSiblingsReflection() => <Reflection>[User$reflection()];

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
