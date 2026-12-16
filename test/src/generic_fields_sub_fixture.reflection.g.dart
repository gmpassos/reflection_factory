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

part of 'generic_fields_sub_fixture.dart';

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
TestSpecialAccountBoxGF TestSpecialAccountBoxGF$fromJson(
  Map<String, Object?> map,
) => TestSpecialAccountBoxGF$reflection.staticInstance.fromJson(map);
// ignore: non_constant_identifier_names
TestSpecialAccountBoxGF TestSpecialAccountBoxGF$fromJsonEncoded(
  String jsonEncoded,
) => TestSpecialAccountBoxGF$reflection.staticInstance.fromJsonEncoded(
  jsonEncoded,
);

class TestSpecialAccountBoxGF$reflection
    extends ClassReflection<TestSpecialAccountBoxGF>
    with __ReflectionMixin {
  static final Expando<TestSpecialAccountBoxGF$reflection> _objectReflections =
      Expando();

  factory TestSpecialAccountBoxGF$reflection([
    TestSpecialAccountBoxGF? object,
  ]) {
    if (object == null) return staticInstance;
    return _objectReflections[object] ??= TestSpecialAccountBoxGF$reflection._(
      object,
    );
  }

  TestSpecialAccountBoxGF$reflection._([TestSpecialAccountBoxGF? object])
    : super(TestSpecialAccountBoxGF, r'TestSpecialAccountBoxGF', object);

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
  TestSpecialAccountBoxGF$reflection withObject([
    TestSpecialAccountBoxGF? obj,
  ]) => TestSpecialAccountBoxGF$reflection(obj)..setupInternalsWith(this);

  static TestSpecialAccountBoxGF$reflection? _withoutObjectInstance;
  @override
  TestSpecialAccountBoxGF$reflection withoutObjectInstance() => staticInstance;

  @override
  Symbol? getSymbol(String? key) => _getSymbol(key);

  static TestSpecialAccountBoxGF$reflection get staticInstance =>
      _withoutObjectInstance ??= TestSpecialAccountBoxGF$reflection._();

  @override
  TestSpecialAccountBoxGF$reflection getStaticInstance() => staticInstance;

  static bool _boot = false;
  static void boot() {
    if (_boot) return;
    _boot = true;
    TestSpecialAccountBoxGF$reflection.staticInstance;
  }

  @override
  bool get hasDefaultConstructor => true;
  @override
  TestSpecialAccountBoxGF? createInstanceWithDefaultConstructor() =>
      TestSpecialAccountBoxGF();

  @override
  bool get hasEmptyConstructor => false;
  @override
  TestSpecialAccountBoxGF? createInstanceWithEmptyConstructor() => null;
  @override
  bool get hasNoRequiredArgsConstructor => false;
  @override
  TestSpecialAccountBoxGF? createInstanceWithNoRequiredArgsConstructor() =>
      null;

  static const List<String> _constructorsNames = const <String>[''];

  @override
  List<String> get constructorsNames => _constructorsNames;

  static final Map<String, ConstructorReflection<TestSpecialAccountBoxGF>>
  _constructors = {};

  @override
  ConstructorReflection<TestSpecialAccountBoxGF>? constructor(
    String constructorName,
  ) {
    var c = _constructors[constructorName];
    if (c != null) return c;
    c = _constructorImpl(constructorName);
    if (c == null) return null;
    _constructors[constructorName] = c;
    return c;
  }

  ConstructorReflection<TestSpecialAccountBoxGF>? _constructorImpl(
    String constructorName,
  ) {
    var lc = constructorName.trim().toLowerCase();

    switch (lc) {
      case '':
        return ConstructorReflection<TestSpecialAccountBoxGF>(
          this,
          TestSpecialAccountBoxGF,
          '',
          () => TestSpecialAccountBoxGF.new,
          null,
          null,
          null,
          null,
          invoker: (a) => TestSpecialAccountBoxGF(),
        );
      default:
        return null;
    }
  }

  static const List<Object> _classAnnotations = <Object>[];

  @override
  List<Object> get classAnnotations => _classAnnotations;

  static const List<Type> _supperTypes = const <Type>[
    TestAccountBoxGF,
    TestBoxGF,
  ];

  @override
  List<Type> get supperTypes => _supperTypes;

  @override
  bool get hasMethodToJson => false;

  @override
  Object? callMethodToJson([TestSpecialAccountBoxGF? obj]) => null;

  static const List<String> _fieldsNames = const <String>['items', 'value'];

  @override
  List<String> get fieldsNames => _fieldsNames;

  static final Map<String, FieldReflection<TestSpecialAccountBoxGF, dynamic>>
  _fieldsNoObject = {};

  final Map<String, FieldReflection<TestSpecialAccountBoxGF, dynamic>>
  _fieldsObject = {};

  @override
  FieldReflection<TestSpecialAccountBoxGF, T>? field<T>(
    String fieldName, [
    TestSpecialAccountBoxGF? obj,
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

  FieldReflection<TestSpecialAccountBoxGF, T>? _fieldNoObjectImpl<T>(
    String fieldName,
  ) {
    final f = _fieldsNoObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestSpecialAccountBoxGF, T>;
    }
    final f2 = _fieldImpl(fieldName, null);
    if (f2 == null) return null;
    _fieldsNoObject[fieldName] = f2;
    return f2 as FieldReflection<TestSpecialAccountBoxGF, T>;
  }

  FieldReflection<TestSpecialAccountBoxGF, T>? _fieldObjectImpl<T>(
    String fieldName,
  ) {
    final f = _fieldsObject[fieldName];
    if (f != null) {
      return f as FieldReflection<TestSpecialAccountBoxGF, T>;
    }
    var f2 = _fieldNoObjectImpl<T>(fieldName);
    if (f2 == null) return null;
    f2 = f2.withObject(object!);
    _fieldsObject[fieldName] = f2;
    return f2;
  }

  FieldReflection<TestSpecialAccountBoxGF, dynamic>? _fieldImpl(
    String fieldName,
    TestSpecialAccountBoxGF? obj,
  ) {
    obj ??= object;

    var lc = fieldName.trim().toLowerCase();

    switch (lc) {
      case 'value':
        return FieldReflection<TestSpecialAccountBoxGF, dynamic>(
          this,
          TestBoxGF,
          __TR.tDynamic,
          'value',
          true,
          (o) =>
              () => o!.value,
          (o) =>
              (v) => o!.value = v,
          obj,
          false,
        );
      case 'items':
        return FieldReflection<TestSpecialAccountBoxGF, dynamic>(
          this,
          TestBoxGF,
          __TR.tListDynamic,
          'items',
          false,
          (o) =>
              () => o!.items,
          (o) =>
              (v) => o!.items = v,
          obj,
          false,
        );
      default:
        return null;
    }
  }

  @override
  Map<String, dynamic> getFieldsValues(
    TestSpecialAccountBoxGF? obj, {
    bool withHashCode = false,
  }) {
    obj ??= object;
    return <String, dynamic>{
      'value': obj?.value,
      'items': obj?.items,
      if (withHashCode) 'hashCode': obj?.hashCode,
    };
  }

  static const List<String> _staticFieldsNames = const <String>[];

  @override
  List<String> get staticFieldsNames => _staticFieldsNames;

  @override
  StaticFieldReflection<TestSpecialAccountBoxGF, T>? staticField<T>(
    String fieldName,
  ) => null;

  static const List<String> _methodsNames = const <String>[];

  @override
  List<String> get methodsNames => _methodsNames;

  @override
  MethodReflection<TestSpecialAccountBoxGF, R>? method<R>(
    String methodName, [
    TestSpecialAccountBoxGF? obj,
  ]) => null;
  static const List<String> _staticMethodsNames = const <String>[];

  @override
  List<String> get staticMethodsNames => _staticMethodsNames;

  @override
  StaticMethodReflection<TestSpecialAccountBoxGF, R>? staticMethod<R>(
    String methodName,
  ) => null;
}

extension TestSpecialAccountBoxGF$reflectionExtension
    on TestSpecialAccountBoxGF {
  /// Returns a [ClassReflection] for type [TestSpecialAccountBoxGF]. (Generated by [ReflectionFactory])
  ClassReflection<TestSpecialAccountBoxGF> get reflection =>
      TestSpecialAccountBoxGF$reflection(this);

  /// Returns a JSON for type [TestSpecialAccountBoxGF]. (Generated by [ReflectionFactory])
  Object? toJson({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJson(null, null, duplicatedEntitiesAsID);

  /// Returns a JSON [Map] for type [TestSpecialAccountBoxGF]. (Generated by [ReflectionFactory])
  Map<String, dynamic>? toJsonMap({bool duplicatedEntitiesAsID = false}) =>
      reflection.toJsonMap(duplicatedEntitiesAsID: duplicatedEntitiesAsID);

  /// Returns an encoded JSON [String] for type [TestSpecialAccountBoxGF]. (Generated by [ReflectionFactory])
  String toJsonEncoded({
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) => reflection.toJsonEncoded(
    pretty: pretty,
    duplicatedEntitiesAsID: duplicatedEntitiesAsID,
  );

  /// Returns a JSON for type [TestSpecialAccountBoxGF] using the class fields. (Generated by [ReflectionFactory])
  Object? toJsonFromFields({bool duplicatedEntitiesAsID = false}) => reflection
      .toJsonFromFields(duplicatedEntitiesAsID: duplicatedEntitiesAsID);
}

List<Reflection> _listSiblingsReflection() => <Reflection>[
  TestSpecialAccountBoxGF$reflection(),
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
