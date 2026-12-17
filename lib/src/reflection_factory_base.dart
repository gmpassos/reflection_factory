import 'dart:async';
import 'dart:collection';
import 'dart:convert' as dart_convert;

import 'package:collection/collection.dart'
    show
        DeepCollectionEquality,
        IterableExtension,
        ListEquality,
        MapEquality,
        binarySearch,
        equalsIgnoreAsciiCase;
import 'package:meta/meta.dart' show protected;
import 'package:pub_semver/pub_semver.dart';

import 'reflection_factory_annotation.dart';
import 'reflection_factory_json.dart';
import 'reflection_factory_type.dart';
import 'reflection_factory_utils.dart';

/// Class with all registered reflections ([ClassReflection]).
class ReflectionFactory {
  // ignore: constant_identifier_names
  static const String VERSION = '2.15.0';

  static final ReflectionFactory _instance = ReflectionFactory._();

  ReflectionFactory._();

  /// Returns the singleton instance of [ReflectionFactory].
  factory ReflectionFactory() => _instance;

  final Map<Type, EnumReflection> _registeredEnumReflection =
      <Type, EnumReflection>{};

  /// Returns `true` if a [EnumReflection] is registered for [enumType].
  bool hasRegisterEnumReflection<O>([Type? enumType]) =>
      _registeredEnumReflection.containsKey(enumType ?? O);

  /// Returns the registered [EnumReflection] for [enumType].
  EnumReflection<O>? getRegisterEnumReflection<O>([Type? enumType]) =>
      _registeredEnumReflection[enumType ?? O] as EnumReflection<O>?;

  /// Returns the registered [EnumReflection] that matches [enumName].
  EnumReflection<O>? getRegisterEnumReflectionByName<O>(String enumName) =>
      _registeredEnumReflection.values.firstWhereOrNull(
        (e) => e.enumName == enumName,
      ) as EnumReflection<O>?;

  /// Called by [EnumReflection] when instantiated for the 1st time.
  void registerEnumReflection<O>(EnumReflection<O> enumReflection) {
    var enumType = enumReflection.enumType;
    var prev = _registeredEnumReflection[enumType];

    if (prev == null || prev.compareTo(enumReflection) < 0) {
      _registeredEnumReflection[enumType] = enumReflection;
    }
  }

  final Map<Type, ClassReflection> _registeredClassReflection =
      <Type, ClassReflection>{};

  /// Returns `true` if a [ClassReflection] is registered for [classType].
  bool hasRegisterClassReflection<O>([Type? classType]) =>
      _registeredClassReflection.containsKey(classType ?? O);

  /// Returns the registered [ClassReflection] for [classType].
  ClassReflection<O>? getRegisterClassReflection<O>([Type? classType]) =>
      _registeredClassReflection[classType ?? O] as ClassReflection<O>?;

  /// Returns the registered [ClassReflection] that matches [className].
  ClassReflection<O>? getRegisterClassReflectionByName<O>(String className) =>
      _registeredClassReflection.values.firstWhereOrNull(
        (e) => e.className == className,
      ) as ClassReflection<O>?;

  /// Called by [ClassReflection] when instantiated for the 1st time.
  void registerClassReflection<O>(ClassReflection<O> classReflection) {
    var classType = classReflection.classType;
    var prev = _registeredClassReflection[classType];

    if (prev == null || prev.compareTo(classReflection) < 0) {
      _registeredClassReflection[classType] = classReflection;
    }
  }

  /// A JSON encodable transformer, that resolves the registered [ClassReflection]
  /// of the passed [object], and calls [ClassReflection.toJson].
  ///
  /// - [toEncodable] to use when there's no registered [ClassReflection] for [object].
  ///   Defaults to `object.toJson`.
  ///
  /// Usually used with:
  /// ```dart
  ///   json.encode(obj, toEncodable: ReflectionFactory.toJsonEncodable);
  /// ````
  static Object? toJsonEncodable(
    dynamic object, {
    Object? Function(dynamic object)? toEncodable,
  }) {
    if (object == null) {
      return null;
    }

    if (object is DateTime) {
      return object.toUtc().toString();
    }

    if (object is Duration) {
      return object.inMilliseconds;
    }

    // `Uri` has no `toJson`, and its runtime type is a private implementation
    // (`_SimpleUri`, `_Uri`) that no reflection can be registered for — so
    // without this it reaches the identity fallback at the end of this method,
    // and whoever called it re-processes the same object forever.
    //
    // `toString()` because `Uri.parse` is its inverse, so the value survives a
    // round trip.
    if (object is Uri) {
      return object.toString();
    }

    var classReflection = _instance.getRegisterClassReflection(
      object.runtimeType,
    );
    if (classReflection != null) {
      return classReflection.toJson(object);
    }

    var enumReflection = _instance.getRegisterEnumReflection(
      object.runtimeType,
    );
    if (enumReflection != null) {
      return enumReflection.toJson(object);
    }

    if (toEncodable != null) {
      return toEncodable(object);
    }

    return JsonEncoder.callToJson(object, fallback: (o) => o);
  }
}

/// Base for reflection.
abstract class Reflection<O> {
  /// The reflected type by this implementation.
  Type get reflectedType;

  /// Register this reflection implementation.
  void register();

  /// Returns `true` if this instances has an associated object ([O]).
  bool get hasObject;

  /// Returns a new instances with [obj] as the associated object ([O]).
  Reflection<O> withObject([O? obj]);

  /// Returns a new instances without an [object] instance.
  Reflection<O> withoutObjectInstance();

  /// Returns a `const` [Symbol] that can be safely used for
  /// named parameters in [Function.apply].
  ///
  /// - NOTE: A non-`const` [Symbol] may not work depending on the
  ///   compiled architecture, such as on Wasm.
  Symbol? getSymbol(String? key);

  /// Returns the Dart language [Version] of the reflected code.
  Version get languageVersion;

  /// Returns `reflection_factory` [Version] used to generate this reflection code.
  Version get reflectionFactoryVersion;

  /// The reflected type name by this implementation. See [reflectedType].
  String get reflectionName;

  /// The reflection level (complexity).
  int get reflectionLevel;

  TypeReflection<O>? _typeReflection;

  /// Returns [reflectedType] as a [TypeReflection].
  TypeReflection<O> get asTypeReflection =>
      _typeReflection ??= TypeReflection<O>(reflectedType);

  /// Returns [reflectedType] as a [TypeInfo].
  TypeInfo get typeInfo => asTypeReflection.typeInfo;

  /// Cast [list] to [reflectedType] if [type] == [reflectedType] or return `null`.
  /// - If [nullable] is `true` casts to a [List] of nullable values.
  List? castList(List list, Type type, {bool nullable = false}) {
    if (type == reflectedType) {
      if (nullable) {
        if (list is List<O?>) {
          return list;
        } else {
          return List<O?>.from(list);
        }
      } else {
        if (list is List<O>) {
          return list;
        } else {
          return List<O>.from(list);
        }
      }
    } else if (type == dynamic) {
      return List<dynamic>.from(list);
    } else if (type == Object) {
      return nullable ? List<Object?>.from(list) : List<Object>.from(list);
    }

    var typeInfo = TypeInfo.fromType(type);

    List? callCast<E>() => list.cast<E>();
    List? callCastNullable<E>() => list.cast<E?>();

    var l = nullable
        ? typeInfo.callCasted(callCastNullable)
        : typeInfo.callCasted(callCast);

    return l;
  }

  /// Cast [set] to [reflectedType] if [type] == [reflectedType] or return `null`.
  /// - If [nullable] is `true` casts to a [Set] of nullable values.
  Set? castSet(Set set, Type type, {bool nullable = false}) {
    if (type == reflectedType) {
      if (nullable) {
        if (set is Set<O?>) {
          return set;
        } else {
          return Set<O?>.from(set);
        }
      } else {
        if (set is Set<O>) {
          return set;
        } else {
          return Set<O>.from(set);
        }
      }
    } else if (type == dynamic) {
      return Set<dynamic>.from(set);
    } else if (type == Object) {
      return nullable ? Set<Object?>.from(set) : Set<Object>.from(set);
    }

    var typeInfo = TypeInfo.fromType(type);

    Set? callCast<E>() => set.cast<E>();
    Set? callCastNullable<E>() => set.cast<E?>();

    var l = nullable
        ? typeInfo.callCasted(callCastNullable)
        : typeInfo.callCasted(callCast);

    return l;
  }

  /// Cast [itr] to [reflectedType] if [type] == [reflectedType] or return `null`.
  /// - If [nullable] is `true` casts to an [Iterable] of nullable values.
  Iterable? castIterable(Iterable itr, Type type, {bool nullable = false}) {
    if (type == reflectedType) {
      if (nullable) {
        if (itr is Iterable<O?>) {
          return itr;
        } else {
          return itr.cast<O?>();
        }
      } else {
        if (itr is Iterable<O>) {
          return itr;
        } else {
          return itr.cast<O>();
        }
      }
    } else if (type == dynamic) {
      return itr.cast<dynamic>();
    } else if (type == Object) {
      return nullable ? itr.cast<Object?>() : itr.cast<Object>();
    }

    var typeInfo = TypeInfo.fromType(type);

    Iterable? callCast<E>() => itr.cast<E>();
    Iterable? callCastNullable<E>() => itr.cast<E?>();

    var l = nullable
        ? typeInfo.callCasted(callCastNullable)
        : typeInfo.callCasted(callCast);
    return l;
  }

  /// Cast [map] keys & values to [reflectedType] if [type] == [reflectedType] or return `null`.
  /// - If [nullable] is `true` casts to a [Map] of nullable key & values.
  /// - See [castMapKeys] and [castMapValues].
  Map? castMap(Map map, TypeInfo typeInfo, {bool nullable = false}) {
    if (!typeInfo.isMap) {
      return map;
    }

    var keyType = typeInfo.argumentType(0) ?? TypeInfo.tDynamic;
    var valueType = typeInfo.argumentType(1) ?? TypeInfo.tDynamic;

    if (keyType.type == reflectedType && valueType.type == reflectedType) {
      var m = nullable
          ? map.map<O?, O?>((key, value) => MapEntry<O?, O?>(key, value))
          : map.map<O, O>((key, value) => MapEntry<O, O>(key, value));

      return m;
    } else if (keyType.type == reflectedType) {
      Map? callVal<V>() => map is Map<O, V>
          ? map
          : map.map<O, V>((key, value) => MapEntry<O, V>(key, value));
      Map? callValNullable<V>() => map is Map<O?, V>
          ? map
          : map.map<O?, V>((key, value) => MapEntry<O?, V>(key, value));

      var m = nullable
          ? valueType.callCasted(callValNullable)
          : valueType.callCasted(callVal);

      return m;
    } else if (valueType.type == reflectedType) {
      Map? callKey<K>() => map is Map<K, O>
          ? map
          : map.map<K, O>((key, value) => MapEntry<K, O>(key, value));
      Map? callKeyNullable<K>() => map is Map<K, O?>
          ? map
          : map.map<K, O?>((key, value) => MapEntry<K, O?>(key, value));

      var m = nullable
          ? keyType.callCasted(callKeyNullable)
          : keyType.callCasted(callKey);

      return m;
    } else {
      Map? callKey<K>() => valueType.callCasted(<V>() {
        return map is Map<K, V>
            ? map
            : map.map<K, V>((key, value) => MapEntry<K, V>(key, value));
      });

      Map? callKeyNullable<K>() => valueType.callCasted(<V>() {
        return map is Map<K, V?>
            ? map
            : map.map<K, V?>((key, value) => MapEntry<K, V?>(key, value));
      });

      var m = nullable
          ? keyType.callCasted(callKeyNullable)
          : keyType.callCasted(callKey);
      return m;
    }
  }

  /// Cast [map] keys to [reflectedType] if [type] == [reflectedType] or return `null`.
  /// - If [nullable] is `true` casts to a [Map] of nullable keys.
  Map? castMapKeys(Map map, TypeInfo typeInfo, {bool nullable = false}) {
    if (!typeInfo.isMap) {
      return map;
    }

    var keyType = typeInfo.argumentType(0) ?? TypeInfo.tDynamic;
    var valueType = typeInfo.argumentType(1) ?? TypeInfo.tDynamic;

    if (keyType.type == reflectedType) {
      Map? callVal<V>() => map is Map<O, V>
          ? map
          : map.map<O, V>((key, value) => MapEntry<O, V>(key, value));
      Map? callValNullable<V>() => map is Map<O?, V>
          ? map
          : map.map<O?, V>((key, value) => MapEntry<O?, V>(key, value));

      var m = nullable
          ? valueType.callCasted(callValNullable)
          : valueType.callCasted(callVal);

      return m;
    } else {
      Map? callKey<K>() => valueType.callCasted(<V>() {
        return map is Map<K, V>
            ? map
            : map.map<K, V>((key, value) => MapEntry<K, V>(key, value));
      });

      // Nullable *keys* (`K?`), not values: this is `castMapKeys`.
      Map? callKeyNullable<K>() => valueType.callCasted(<V>() {
        return map is Map<K?, V>
            ? map
            : map.map<K?, V>((key, value) => MapEntry<K?, V>(key, value));
      });

      var m = nullable
          ? keyType.callCasted(callKeyNullable)
          : keyType.callCasted(callKey);
      return m;
    }
  }

  /// Cast [map] values to [reflectedType] if [type] == [reflectedType] or return `null`.
  /// - If [nullable] is `true` casts to a [Map] of nullable values.
  Map? castMapValues(Map map, TypeInfo typeInfo, {bool nullable = false}) {
    if (!typeInfo.isMap) {
      return map;
    }

    var keyType = typeInfo.argumentType(0) ?? TypeInfo.tDynamic;
    var valueType = typeInfo.argumentType(1) ?? TypeInfo.tDynamic;

    if (valueType.type == reflectedType) {
      Map? callKey<K>() => map is Map<K, O>
          ? map
          : map.map<K, O>((key, value) => MapEntry<K, O>(key, value));
      Map? callKeyNullable<K>() => map is Map<K, O?>
          ? map
          : map.map<K, O?>((key, value) => MapEntry<K, O?>(key, value));

      var m = nullable
          ? keyType.callCasted(callKeyNullable)
          : keyType.callCasted(callKey);

      return m;
    } else {
      Map? callKey<K>() => valueType.callCasted(<V>() {
        return map is Map<K, V>
            ? map
            : map.map<K, V>((key, value) => MapEntry<K, V>(key, value));
      });

      Map? callKeyNullable<K>() => valueType.callCasted(<V>() {
        return map is Map<K, V?>
            ? map
            : map.map<K, V?>((key, value) => MapEntry<K, V?>(key, value));
      });

      var m = nullable
          ? keyType.callCasted(callKeyNullable)
          : keyType.callCasted(callKey);
      return m;
    }
  }

  /// Cast [o] to a collection represented by [typeInfo].
  /// - If [nullable] is `true` casts to a collection of nullable values.
  /// - See: [castList], [castSet], [castIterable], [castMap].
  Object? castCollection(
    dynamic o,
    TypeInfo typeInfo, {
    bool nullable = false,
  }) {
    if (o == null) return null;

    var mainType = typeInfo.argumentType(0) ?? typeInfo;

    if (typeInfo.isSet) {
      return castSet(o, mainType.type, nullable: nullable);
    } else if (typeInfo.isList) {
      return castList(o, mainType.type, nullable: nullable);
    } else if (typeInfo.isIterable) {
      return castIterable(o, mainType.type, nullable: nullable);
    } else if (typeInfo.isMap) {
      return castMap(o, typeInfo, nullable: nullable);
    }

    return null;
  }

  /// Calls [function] with correct casting for this [Reflection].
  R callCasted<R>(R Function<E>(Reflection<E> reflection) function);

  /// Returns a [List] of siblings [Reflection] (declared in the same code unit).
  List<Reflection> siblingsReflection();

  /// Returns a [Reflection] for [type], [obj] or [T].
  Reflection<T>? siblingReflectionFor<T>({T? obj, Type? type}) {
    type ??= obj?.runtimeType ?? T;

    var reflectionForType = siblingsReflection()
        .where((c) => c.reflectedType == type)
        .firstOrNull;
    // Nullable cast: `firstOrNull` returns `null` when there is no sibling
    // for [type], and the declared return type is nullable.
    return reflectionForType as Reflection<T>?;
  }

  /// Returns a `const` [List] of class annotations.
  List<Object> get classAnnotations;

  /// Returns a `const` [List] of fields names.
  List<String> get fieldsNames;

  /// Returns a JSON.
  Object? toJson([O? obj, JsonEncoder? jsonEncoder]);

  /// Returns a JSON [Map].
  Map<String, Object?>? toJsonMap({O? obj, JsonEncoder? jsonEncoder});

  /// Returns a JSON encoded. See [toJson].
  String toJsonEncoded({O? obj, JsonEncoder? jsonEncoder, bool pretty = false});

  /// Returns an object instances from [json].
  O fromJson(Object? json);

  /// Returns an object instances from [jsonEncoded].
  O fromJsonEncoded(String jsonEncoded);
}

/// Base for Enum reflection.
abstract class EnumReflection<O> extends Reflection<O>
    implements Comparable<EnumReflection> {
  /// Then reflected enum [Type].
  final Type enumType;

  /// Then reflected enum name (without minification).
  final String enumName;

  final O? object;

  EnumReflection(this.enumType, this.enumName, [this.object]) {
    register();
  }

  @override
  Type get reflectedType => enumType;

  @override
  String get reflectionName => enumName;

  /// Returns `true` if this instances has an associated object ([O]).
  @override
  bool get hasObject => object != null;

  /// Returns a new instances with [obj] as the associated object ([O]).
  @override
  EnumReflection<O> withObject([O? obj]);

  /// Returns a new instances without an [object] instance.
  @override
  EnumReflection<O> withoutObjectInstance() =>
      hasObject ? getStaticInstance() : this;

  /// Returns the `staticInstance` of the generated [EnumReflection].
  EnumReflection<O> getStaticInstance();

  /// Returns the Dart language [Version] of the reflected code.
  @override
  Version get languageVersion;

  /// Returns `reflection_factory` [Version] used to generate this reflection code.
  @override
  Version get reflectionFactoryVersion;

  /// Called automatically when instantiated.
  /// Registers this reflection into [ReflectionFactory].
  @override
  void register() {
    if (!ReflectionFactory().hasRegisterEnumReflection(enumType)) {
      var er = withoutObjectInstance();
      ReflectionFactory().registerEnumReflection(er);
    }
  }

  @override
  int get reflectionLevel => fieldsNames.length;

  /// Calls [function] with correct casting for [EnumReflection].
  @override
  R callCasted<R>(R Function<E>(EnumReflection<E> enumReflection) function) {
    return function<O>(this);
  }

  /// Returns a [List] of siblings [ClassReflection] (declared in the same code unit).
  List<EnumReflection> siblingsEnumReflection() =>
      siblingsReflection().whereType<EnumReflection>().toList();

  /// Returns a [siblingsEnumReflection] for [type], [obj] or [T].
  EnumReflection<T>? siblingEnumReflectionFor<T>({T? obj, Type? type}) {
    type ??= obj?.runtimeType ?? T;

    var enumReflectionForType = siblingsEnumReflection()
        .where((c) => c.enumType == type)
        .firstOrNull;
    return enumReflectionForType as EnumReflection<T>?;
  }

  /// Returns a `const` [List] of class annotations.
  @override
  List<Object> get classAnnotations;

  /// Returns a `const` [List] of static fields names.
  List<String> get staticFieldsNames;

  /// Returns a `const` [List] of fields names.
  @override
  List<String> get fieldsNames;

  /// Returns a `const` [Map] of values by name.
  Map<String, O> get valuesByName;

  /// Returns a [List] of values names.
  List<String> get valuesNames => valuesByName.keys.toList();

  /// Returns the Enum values.
  List<O> get values;

  String? name([O? obj]) {
    obj ??= object;

    if (obj == null) {
      return null;
    }

    return getName(obj);
  }

  /// Returns an Enum instance by [o].
  ///
  /// Accepts an enum value name (E.g.: `a`) or a [String] derived from
  /// [Enum.toString], prefixed with the enum type name (E.g.: `EFoo.a`).
  O? from(Object? o) {
    if (o == null) {
      return null;
    } else if (o is O) {
      return o as O;
    }

    var s = o.toString().trim();

    if (s.startsWith('"') || s.startsWith("'")) {
      s = s.substring(1).trim();
    }

    if (s.endsWith('"') || s.endsWith("'")) {
      s = s.substring(0, s.length - 1).trim();
    }

    // A `String` derived from `Enum.toString` (E.g.: `EFoo.a`).
    // Checked before any lookup, since an enum value name can't contain a `.`:
    var idx = s.indexOf('.');
    if (idx >= 0) {
      var typeName = s.substring(0, idx).trim();
      var name = s.substring(idx + 1).trim();

      if (name.isEmpty || !equalsIgnoreAsciiCase(typeName, enumName)) {
        return null;
      }

      s = name;
    }

    return _fromName(s);
  }

  /// Returns an Enum instance by its [name] (case-insensitive fallback).
  O? _fromName(String name) {
    var obj = valuesByName[name];
    if (obj != null) {
      return obj;
    }

    for (var e in valuesByName.entries) {
      if (equalsIgnoreAsciiCase(e.key, name)) {
        return e.value;
      }
    }

    return null;
  }

  /// Returns the name of [enumInstance].
  String? getName(O? enumInstance) {
    if (enumInstance == null) {
      return null;
    }

    for (var e in valuesByName.entries) {
      if (e.value == enumInstance) {
        return e.key;
      }
    }

    return null;
  }

  /// Returns the index of [enumInstance].
  int? getIndex(O? enumInstance) {
    if (enumInstance == null) {
      return null;
    }

    for (var e in valuesByName.entries) {
      var value = e.value;
      if (value == enumInstance) {
        return values.indexOf(value);
      }
    }

    return null;
  }

  /// Returns a enum instance as a JSON value.
  @override
  String? toJson([O? obj, JsonEncoder? jsonEncoder]) {
    obj ??= object;
    if (obj == null) {
      return null;
    }

    if (jsonEncoder == null) {
      var name = getName(obj);
      return name;
    } else {
      return jsonEncoder.toJson(obj, autoResetEntityCache: false);
    }
  }

  /// Returns a enum instance as a JSON [Map].
  @override
  Map<String, Object>? toJsonMap({O? obj, JsonEncoder? jsonEncoder}) {
    obj ??= object;
    if (obj == null) return null;

    var name = getName(obj)!;
    var index = getIndex(obj)!;

    return {'name': name, 'index': index};
  }

  /// Returns a JSON encoded. See [toJson].
  @override
  String toJsonEncoded({
    O? obj,
    JsonEncoder? jsonEncoder,
    bool pretty = false,
  }) {
    obj ??= object;

    if (jsonEncoder == null) {
      var name = getName(obj);
      return dart_convert.json.encode(name);
    } else {
      return jsonEncoder.encode(obj, pretty: pretty);
    }
  }

  /// Returns an Enum instance from [json].
  ///
  /// See [from].
  @override
  O fromJson(Object? json) {
    if (json == null) {
      throw StateError("Null JSON for enum: $enumName");
    }

    var o = from(json);
    if (o == null) {
      throw StateError("No enum `$enumName` for JSON: $json");
    }

    return o;
  }

  /// Returns an Enum instance from [jsonEncoded].
  @override
  O fromJsonEncoded(String jsonEncoded) {
    return from(jsonEncoded)!;
  }

  @override
  int compareTo(EnumReflection other) {
    var cmp = reflectionLevel.compareTo(other.reflectionLevel);
    if (cmp == 0) {
      cmp = enumName.compareTo(other.enumName);
    }
    return cmp;
  }

  @override
  String toString() {
    return 'EnumReflection{ enum: $enumName }${object != null ? '<$object>' : ''}';
  }
}

typedef OnConstructorInvocationError = void Function(
  ConstructorReflection constructor,
  MethodInvocation methodInvocation,
  Map<String, dynamic> map,
  Object? error,
);

/// Base for Class reflection.
abstract class ClassReflection<O> extends Reflection<O>
    implements Comparable<ClassReflection> {
  /// The reflected class [Type].
  final Type classType;

  /// The reflected class name (without minification).
  final String className;

  final O? object;

  ClassReflection(this.classType, this.className, [this.object]) {
    register();
  }

  @override
  Type get reflectedType => classType;

  @override
  String get reflectionName => className;

  /// Returns `true` if this instances has an associated object ([O]).
  @override
  bool get hasObject => object != null;

  /// Returns a new instances with [obj] as the associated object ([O]).
  @override
  ClassReflection<O> withObject([O? obj]);

  /// Setups the internal fields of `this` instance using already computed fields of [o].
  /// Used by [withObject].
  void setupInternalsWith(ClassReflection o) => o.setupInternalsOf(this);

  /// Setups the internal fields of [o] instance using already computed fields of `this`.
  /// Used by [withObject].
  void setupInternalsOf(ClassReflection o) => o
    .._allConstructors = _allConstructors
    .._allFieldsNoObject = _allFieldsNoObject
    .._allMethodsNoObject = _allMethodsNoObject
    .._allStaticFields = _allStaticFields
    .._allStaticMethods = _allStaticMethods
    .._entityFieldsNoObject = _entityFieldsNoObject
    .._fieldsJsonNameAliases = _fieldsJsonNameAliases
    .._fieldsJsonNameAliasesReverse = _fieldsJsonNameAliasesReverse
    .._fieldsWithJsonFieldHidden = _fieldsWithJsonFieldHidden
    .._fieldsWithJsonFieldVisible = _fieldsWithJsonFieldVisible
    .._fieldsWithJsonNameAlias = _fieldsWithJsonNameAlias
    .._getBestConstructorForMapCache = _getBestConstructorForMapCache
    .._hasFieldWithoutSetter = _hasFieldWithoutSetter
    .._hasFinalField = _hasFinalField
    .._hasJsonConstructor = _hasJsonConstructor
    .._hasJsonConstructorMandatory = _hasJsonConstructorMandatory
    .._hasJsonNameAlias = _hasJsonNameAlias
    .._jsonConstructors = _jsonConstructors
    .._jsonConstructorsMandatory = _jsonConstructorsMandatory;

  /// Returns a new instances without an [object] instance.
  @override
  ClassReflection<O> withoutObjectInstance() =>
      hasObject ? getStaticInstance() : this;

  /// Returns the `staticInstance` of the generated [ClassReflection].
  ClassReflection<O> getStaticInstance();

  /// Called automatically when instantiated.
  /// Registers this reflection into [ReflectionFactory].
  @override
  void register() {
    if (!ReflectionFactory().hasRegisterClassReflection(classType)) {
      var cr = withoutObjectInstance();
      ReflectionFactory().registerClassReflection(cr);
    }
  }

  /// Returns the Dart language [Version] of the reflected code.
  @override
  Version get languageVersion;

  /// Returns `reflection_factory` [Version] used to generate this reflection code.
  @override
  Version get reflectionFactoryVersion;

  @override
  int get reflectionLevel =>
      fieldsNames.length +
      staticFieldsNames.length +
      (methodsNames.length * 2) +
      (staticMethodsNames.length * 2);

  /// Calls [function] with correct casting for [ClassReflection].
  @override
  R callCasted<R>(R Function<E>(ClassReflection<E> classReflection) function) {
    return function<O>(this);
  }

  /// Returns a [List] of siblings [ClassReflection] (declared in the same code unit).
  List<ClassReflection> siblingsClassReflection() =>
      siblingsReflection().whereType<ClassReflection>().toList();

  /// Returns a [siblingsClassReflection] for [type], [obj] or [T].
  ClassReflection<T>? siblingClassReflectionFor<T>({T? obj, Type? type}) {
    type ??= obj?.runtimeType ?? T;

    var classReflectionForType = siblingsClassReflection()
        .where((c) => c.classType == type)
        .firstOrNull;
    return classReflectionForType as ClassReflection<T>?;
  }

  /// Returns a `const` [List] of class annotations.
  @override
  List<Object> get classAnnotations;

  /// Returns a list of supper types.
  List<Type> get supperTypes;

  List<FieldReflection<O, dynamic>>? _fieldsWithJsonFieldHidden;

  /// Returns the fields with a [JsonField.hidden].
  List<FieldReflection<O, dynamic>> get fieldsWithJsonFieldHidden =>
      _fieldsWithJsonFieldHidden ??=
          List<FieldReflection<O, dynamic>>.unmodifiable(
            allFields().where((f) => f.hasJsonFieldHidden),
          );

  List<FieldReflection<O, dynamic>>? _fieldsWithJsonFieldVisible;

  /// Returns the fields with a [JsonField.visible].
  List<FieldReflection<O, dynamic>> get fieldsWithJsonFieldVisible =>
      _fieldsWithJsonFieldVisible ??=
          List<FieldReflection<O, dynamic>>.unmodifiable(
            allFields().where((f) => f.hasJsonFieldVisible),
          );

  /// Returns `true` if any field uses a [JsonField.hidden].
  bool get hasJsonFieldHidden => fieldsWithJsonFieldHidden.isNotEmpty;

  /// Returns `true` if any field uses a [JsonField.visible].
  bool get hasJsonFieldVisible => fieldsWithJsonFieldVisible.isNotEmpty;

  Map<String, String>? _fieldsJsonNameAliases;

  /// Returns a [Map] with the fields names aliases.
  Map<String, String> get fieldsJsonNameAliases =>
      _fieldsJsonNameAliases ??= UnmodifiableMapView(
        Map<String, String>.fromEntries(
          fieldsWithJsonNameAlias.map((f) => MapEntry(f.name, f.jsonName)),
        ),
      );

  Map<String, String>? _fieldsJsonNameAliasesReverse;

  /// A reverse [Map] (value, key) of [fieldsJsonNameAliases].
  Map<String, String> get fieldsJsonNameAliasesReverse =>
      _fieldsJsonNameAliasesReverse ??= UnmodifiableMapView(
        fieldsJsonNameAliases.map((key, value) => MapEntry(value, key)),
      );

  List<FieldReflection<O, dynamic>>? _fieldsWithJsonNameAlias;

  /// Returns the fields with a valid [JsonFieldAlias].
  List<FieldReflection<O, dynamic>> get fieldsWithJsonNameAlias =>
      _fieldsWithJsonNameAlias ??=
          List<FieldReflection<O, dynamic>>.unmodifiable(
            allFields().where((f) => f.hasJsonNameAlias),
          );

  bool? _hasJsonNameAlias;

  /// Returns `true` if any field or constructor parameter uses a [JsonFieldAlias].
  bool get hasJsonNameAlias => _hasJsonNameAlias ??=
      fieldsWithJsonNameAlias.isNotEmpty ||
      allConstructors().any((c) => c.hasJsonNameAlias);

  List<ConstructorReflection<O>>? _jsonConstructors;

  List<ConstructorReflection<O>> get jsonConstructors =>
      _jsonConstructors ??= List<ConstructorReflection<O>>.unmodifiable(
        allConstructors().where((e) => e.hasJsonConstructor),
      );

  List<ConstructorReflection<O>>? _jsonConstructorsMandatory;

  List<ConstructorReflection<O>> get jsonConstructorsMandatory =>
      _jsonConstructorsMandatory ??=
          List<ConstructorReflection<O>>.unmodifiable(
            jsonConstructors.where((e) => e.hasJsonConstructorMandatory),
          );

  bool? _hasJsonConstructor;

  /// Returns `true` if some constructor has a [JsonConstructor] annotation.
  bool get hasJsonConstructor =>
      _hasJsonConstructor ??= jsonConstructors.isNotEmpty;

  bool? _hasJsonConstructorMandatory;

  /// Returns `true` if some constructor has a [JsonConstructor.mandatory] annotation.
  bool get hasJsonConstructorMandatory => _hasJsonConstructorMandatory ??=
      jsonConstructors.any((e) => e.hasJsonConstructorMandatory);

  /// Returns `true` if the class has a default constructor.
  bool get hasDefaultConstructor;

  /// Creates an instance using the default constructor (if present),
  /// other wise returns `null`.
  O? createInstanceWithDefaultConstructor();

  /// Returns `true` if the class has an empty constructor.
  bool get hasEmptyConstructor;

  /// Creates an instance using an empty constructor (if present),
  /// other wise returns `null`.
  ///
  /// An empty constructor is a named constructor that can be called without parameters.
  ///
  /// Will return the first matching constructor in the following order:
  /// - An empty constructor with the names: `empty`, `create` or `def` (in this order).
  /// - First empty constructor with any name.
  O? createInstanceWithEmptyConstructor();

  /// Returns `true` if the class has a constructor without required arguments.
  bool get hasNoRequiredArgsConstructor;

  /// Creates an instance using a constructor without required arguments (if present),
  /// other wise returns `null`.
  O? createInstanceWithNoRequiredArgsConstructor();

  /// Creates an instances calling [createInstanceWithDefaultConstructor] or
  /// [createInstanceWithEmptyConstructor] or
  /// [createInstanceWithNoRequiredArgsConstructor].
  O? createInstance() =>
      createInstanceWithDefaultConstructor() ??
      createInstanceWithEmptyConstructor() ??
      createInstanceWithNoRequiredArgsConstructor();

  /// Returns `true` if [createInstance] can return an instantiated instance
  /// without any constructor argument.
  bool get canCreateInstanceWithoutArguments =>
      hasDefaultConstructor ||
      hasEmptyConstructor ||
      hasNoRequiredArgsConstructor;

  /// Returns a `const` [List] of constructors names.
  List<String> get constructorsNames;

  List<ConstructorReflection<O>>? _allConstructors;

  /// Returns a [List] with all constructors [ConstructorReflection].
  List<ConstructorReflection<O>> allConstructors() =>
      _allConstructors ??= List<ConstructorReflection<O>>.unmodifiable(
        constructorsNames.map((e) => constructor(e)!),
      );

  /// The [ConstructorReflection]s already built by [constructor], by
  /// constructor name. Kept on the [getStaticInstance] (one per class): a
  /// constructor reflection doesn't depend on [object].
  ///
  /// Created on first use, so only there: every `withObject` reflection
  /// (kept per object) would otherwise carry an empty map.
  Map<String, ConstructorReflection<O>>? _constructorsCache;

  /// Returns a [ConstructorReflection] for [constructorName].
  ///
  /// Built once per class by [constructorImpl] (generated code) and cached.
  /// Code generated before `2.15.0` overrides this method instead.
  ConstructorReflection<O>? constructor(String constructorName) {
    var cache = getStaticInstance()._constructorsCache ??= {};
    var c = cache[constructorName];
    if (c != null) return c;
    c = constructorImpl(constructorName);
    if (c == null) return null;
    cache[constructorName] = c;
    return c;
  }

  /// Builds the [ConstructorReflection] for [constructorName], or `null` if
  /// the class has no such constructor. Implemented by the generated code
  /// (since `2.15.0`): called by [constructor], which caches it.
  @protected
  ConstructorReflection<O>? constructorImpl(String constructorName) => null;

  /// Returns the best [ConstructorReflection] for [requiredParameters], [optionalParameters],
  /// [nullableParameters] and [presentParameters].
  ///
  /// See [getBestConstructorsFor].
  ConstructorReflection<O>? getBestConstructorFor({
    Iterable<String> requiredParameters = const <String>[],
    Iterable<String> optionalParameters = const <String>[],
    Iterable<String> nullableParameters = const <String>[],
    Iterable<String> presentParameters = const <String>[],
    bool jsonName = false,
  }) {
    var constructors = getBestConstructorsFor(
      requiredParameters: requiredParameters,
      optionalParameters: optionalParameters,
      nullableParameters: nullableParameters,
      presentParameters: presentParameters,
      jsonName: jsonName,
    );

    return constructors.firstOrNull;
  }

  /// Returns a [List] of the  best [ConstructorReflection] for [requiredParameters], [optionalParameters],
  /// [nullableParameters] and [presentParameters].
  List<ConstructorReflection<O>> getBestConstructorsFor({
    Iterable<String> requiredParameters = const <String>[],
    Iterable<String> optionalParameters = const <String>[],
    Iterable<String> nullableParameters = const <String>[],
    Iterable<String> presentParameters = const <String>[],
    bool allowEmptyConstructors = true,
    bool allowOptionalOnlyConstructors = true,
    bool jsonName = false,
  }) {
    if (nullableParameters is! List && nullableParameters is! Set) {
      nullableParameters = nullableParameters.toList(growable: false);
    }

    var constructors = allConstructors().toList();
    if (constructors.isEmpty) return <ConstructorReflection<O>>[];

    if (!allowEmptyConstructors) {
      var emptyConstructors = constructors
          .where((c) => c.parametersLength == 0)
          .toList();

      if (emptyConstructors.isNotEmpty) {
        constructors = constructors
            .where((c) => !emptyConstructors.contains(c))
            .toList();
      }

      if (constructors.isEmpty) return <ConstructorReflection<O>>[];
    }

    if (!allowOptionalOnlyConstructors) {
      var optionalOnlyConstructors = constructors
          .where(
            (c) =>
                (c.normalParameters.isEmpty &&
                c.optionalParameters.none((c) => c.required) &&
                c.namedParameters.values.none((c) => c.required)),
          )
          .toList();

      if (optionalOnlyConstructors.isNotEmpty) {
        constructors = constructors
            .where((c) => !optionalOnlyConstructors.contains(c))
            .toList();
      }

      if (constructors.isEmpty) return <ConstructorReflection<O>>[];
    }

    var presentParametersResolved = presentParameters.toSet();

    String paramNameResolver(ParameterReflection p, String name) {
      var f = field(p.name);
      var alias = f?.jsonFieldAliasAnnotations.alias;
      return alias ?? name;
    }

    var paramNameResolverJson = jsonName ? paramNameResolver : null;

    var invalidConstructors = constructors.where((c) {
      var paramsRequired = c
          .parametersNamesWhere(
            (p) => p.required && !p.nullable,
            jsonName: jsonName,
            nameResolver: paramNameResolverJson,
          )
          .toList();
      return _elementsInCount(
            presentParameters,
            paramsRequired,
            _nameNormalizer,
          ) <
          paramsRequired.length;
    }).toList();

    if (invalidConstructors.isNotEmpty) {
      constructors = constructors
          .where((c) => !invalidConstructors.contains(c))
          .toList();

      if (constructors.isEmpty) return <ConstructorReflection<O>>[];
    }

    if (requiredParameters.isNotEmpty) {
      var constructorsWithRequired = constructors.where((c) {
        var paramsAll = c
            .parametersNamesWhere(
              (p) => true,
              jsonName: jsonName,
              nameResolver: paramNameResolverJson,
            )
            .toList();
        return _elementsInCount<String>(
              requiredParameters,
              paramsAll,
              _nameNormalizer,
            ) ==
            requiredParameters.length;
      }).toList();

      constructors = constructorsWithRequired;
      if (constructors.isEmpty) return <ConstructorReflection<O>>[];

      presentParametersResolved.addAll(requiredParameters);
    }

    if (nullableParameters.isNotEmpty) {
      var constructorsWithNullables = constructors.where((c) {
        var paramsNullable = c
            .parametersNamesWhere(
              (p) => p.nullable || !p.required,
              jsonName: jsonName,
              nameResolver: paramNameResolverJson,
            )
            .toList();
        return _elementsInCount(
              nullableParameters,
              paramsNullable,
              _nameNormalizer,
            ) ==
            nullableParameters.length;
      }).toList();

      constructors = constructorsWithNullables;
      if (constructors.isEmpty) return <ConstructorReflection<O>>[];

      presentParametersResolved.addAll(nullableParameters);
    }

    presentParametersResolved.addAll(optionalParameters);

    constructors = constructors.where((c) {
      var paramsRequired = c
          .parametersNamesWhere(
            (p) => p.required,
            jsonName: jsonName,
            nameResolver: paramNameResolverJson,
          )
          .toList();
      return _elementsInCount<String>(
            presentParametersResolved,
            paramsRequired,
            _nameNormalizer,
          ) ==
          paramsRequired.length;
    }).toList();

    if (constructors.length <= 1) {
      return constructors;
    }

    var constructorsInfo = Map.fromEntries(
      constructors.map((c) {
        var requiredCount = c
            .getParametersByNames(requiredParameters, jsonName: jsonName)
            .length;
        var optionalCount = c
            .getParametersByNames(optionalParameters, jsonName: jsonName)
            .length;
        return MapEntry(c, [requiredCount, optionalCount]);
      }),
    );

    constructors.sort((c1, c2) {
      var i1 = constructorsInfo[c1]!;
      var i2 = constructorsInfo[c2]!;

      var req1 = i1[0];
      var req2 = i2[0];

      var cmp = req2.compareTo(req1);
      if (cmp == 0) {
        var opt1 = i1[1];
        var opt2 = i2[1];
        cmp = opt2.compareTo(opt1);
      }
      return cmp;
    });

    return constructors;
  }

  static String _nameNormalizer(String name) {
    var n = name.toLowerCase().trim();
    if (n.startsWith('_')) {
      n = n.substring(1);
    }
    return n;
  }

  static int _elementsInCount<T>(
    Iterable<T> list,
    List<T> inList, [
    T Function(T)? normalizer,
  ]) => _elementsIn(list, inList, normalizer).length;

  static Iterable<T> _elementsIn<T>(
    Iterable<T> list,
    Iterable<T> inList, [
    T Function(T)? normalizer,
  ]) {
    if (normalizer != null) {
      inList = inList.map(normalizer).toList();
      var lIn = list.map(normalizer).where((e) => inList.contains(e));
      return lIn;
    } else {
      var lIn = list.where((e) => inList.contains(e));
      return lIn;
    }
  }

  /// Returns a `const` [List] of fields names.
  @override
  List<String> get fieldsNames;

  List<FieldReflection<O, dynamic>>? _allFieldsNoObject;

  List<FieldReflection<O, dynamic>> _allFieldsNoObjectImpl() {
    var allFieldsNoObject = _allFieldsNoObject;
    if (allFieldsNoObject == null) {
      var staticInstance = getStaticInstance();
      _allFieldsNoObject = allFieldsNoObject =
          List<FieldReflection<O, dynamic>>.unmodifiable(
            staticInstance.fieldsNames.map((e) => staticInstance.field(e)!),
          );
    }
    return allFieldsNoObject;
  }

  List<FieldReflection<O, dynamic>>? _allFieldsObject;

  List<FieldReflection<O, dynamic>> _allFieldsObjectImpl() {
    final obj = object;
    if (obj == null) {
      throw StateError("Null `object`");
    }
    return _allFieldsObject ??= List<FieldReflection<O, dynamic>>.unmodifiable(
      _allFieldsNoObjectImpl().map((e) => e.withObject(obj)),
    );
  }

  /// Returns a [List] with all fields [FieldReflection].
  List<FieldReflection<O, dynamic>> allFields([O? obj]) {
    if (obj == null) {
      if (object != null) {
        return _allFieldsObjectImpl();
      } else {
        return _allFieldsNoObjectImpl();
      }
    } else if (identical(obj, object)) {
      return _allFieldsObjectImpl();
    }

    return _allFieldsNoObjectImpl().map((f) => f.withObject(obj)).toList();
  }

  bool? _hasFinalField;

  /// Returns `true` if some [field] is final (ignoring `hashCode`).
  bool get hasFinalField =>
      _hasFinalField ??= fieldsWhere((f) => f.name != 'hashCode' && f.isFinal)
          .isNotEmpty;

  bool? _hasFieldWithoutSetter;

  /// Returns `true` if some [field] doesn't have a setter (ignoring `hashCode`).
  bool get hasFieldWithoutSetter => _hasFieldWithoutSetter ??= fieldsWhere(
    (f) => f.name != 'hashCode' && !f.hasSetter,
  ).isNotEmpty;

  /// Returns a `const` [List] of static fields names.
  List<String> get staticFieldsNames;

  List<StaticFieldReflection<O, dynamic>>? _allStaticFields;

  /// Returns a [List] with all static fields [FieldReflection].
  List<StaticFieldReflection<O, dynamic>> allStaticFields() =>
      _allStaticFields ??= List<StaticFieldReflection<O, dynamic>>.unmodifiable(
        staticFieldsNames.map((e) => staticField(e)!),
      );

  /// The [FieldReflection]s without an object already built by [field], by
  /// field name. Used on the [getStaticInstance] (one per class).
  ///
  /// Created on first use, so only there: every `withObject` reflection
  /// (kept per object) would otherwise carry an empty map.
  Map<String, FieldReflection<O, dynamic>>? _fieldsNoObjectCache;

  /// The [FieldReflection]s with this instance's [object], by field name:
  /// [_fieldsNoObjectCache]'s ones `withObject(object)`. Created on first
  /// use (a reflection whose fields aren't looked up has none).
  Map<String, FieldReflection<O, dynamic>>? _fieldsObjectCache;

  /// Returns a [FieldReflection] for [fieldName], with the optional associated [obj].
  ///
  /// Built once per class by [fieldImpl] (generated code) and cached; with
  /// this instance's [object], cached per instance. Code generated before
  /// `2.15.0` overrides this method instead.
  FieldReflection<O, T>? field<T>(String fieldName, [O? obj]) {
    if (obj == null) {
      if (object != null) {
        return _fieldObject<T>(fieldName);
      } else {
        return _fieldNoObject<T>(fieldName);
      }
    } else if (identical(obj, object)) {
      return _fieldObject<T>(fieldName);
    }
    return _fieldNoObject<T>(fieldName)?.withObject(obj);
  }

  /// The [field] without an object: from [_fieldsNoObjectCache] of the
  /// [getStaticInstance], built by [fieldImpl] once.
  FieldReflection<O, T>? _fieldNoObject<T>(String fieldName) {
    var cache = getStaticInstance()._fieldsNoObjectCache ??= {};
    var f = cache[fieldName];
    if (f != null) return f as FieldReflection<O, T>;
    var f2 = fieldImpl(fieldName, null);
    if (f2 == null) return null;
    cache[fieldName] = f2;
    return f2 as FieldReflection<O, T>;
  }

  /// The [field] with this instance's [object]: from [_fieldsObjectCache],
  /// or [_fieldNoObject] `withObject(object)`.
  FieldReflection<O, T>? _fieldObject<T>(String fieldName) {
    var f = _fieldsObjectCache?[fieldName];
    if (f != null) return f as FieldReflection<O, T>;
    var f2 = _fieldNoObject<T>(fieldName);
    if (f2 == null) return null;
    f2 = f2.withObject(object as O);
    (_fieldsObjectCache ??= {})[fieldName] = f2;
    return f2;
  }

  /// Builds the [FieldReflection] for [fieldName] (with [obj], usually
  /// `null`), or `null` if the class has no such field. Implemented by the
  /// generated code (since `2.15.0`): called by [field], which caches it.
  @protected
  FieldReflection<O, dynamic>? fieldImpl(String fieldName, O? obj) => null;

  /// Returns a static [FieldReflection] for [fieldName].
  StaticFieldReflection<O, T>? staticField<T>(String fieldName);

  List<FieldReflection<O, dynamic>>? _entityFieldsNoObject;

  List<FieldReflection<O, dynamic>> _entityFieldsNoObjectImpl() {
    var entityFieldsNoObject = _entityFieldsNoObject;
    if (entityFieldsNoObject == null) {
      var staticInstance = getStaticInstance();
      _entityFieldsNoObject = entityFieldsNoObject = UnmodifiableListView(
        staticInstance
            ._allFieldsNoObjectImpl()
            .where((f) => f.isEntityField)
            .toList(growable: false),
      );
    }
    return entityFieldsNoObject;
  }

  List<FieldReflection<O, dynamic>>? _entityFieldsObject;

  List<FieldReflection<O, dynamic>> _entityFieldsObjectImpl() {
    final obj = object;
    if (obj == null) {
      throw StateError("Null `object`");
    }

    return _entityFieldsObject ??= UnmodifiableListView(
      _entityFieldsNoObjectImpl()
          .map((f) => f.withObject(obj))
          .toList(growable: false),
    );
  }

  /// [fieldsWhere] [FieldReflection.isEntityField].
  List<FieldReflection<O, dynamic>> entityFields([O? obj]) {
    if (obj == null) {
      if (object != null) {
        return _entityFieldsObjectImpl();
      } else {
        return _entityFieldsNoObjectImpl();
      }
    } else if (identical(obj, object)) {
      return _entityFieldsObjectImpl();
    }

    return _entityFieldsNoObjectImpl().map((f) => f.withObject(obj)).toList();
  }

  /// Returns a [List] of fields [FieldReflection] that matches [test].
  Iterable<FieldReflection<O, dynamic>> fieldsWhere(
    bool Function(FieldReflection<O, dynamic> f) test, [
    O? obj,
  ]) {
    return allFields(obj).where(test);
  }

  /// Returns a [List] of fields names that matches [test].
  Iterable<String> entityFieldsNamesWhere(
    bool Function(FieldReflection<O, dynamic> f) test, [
    O? obj,
    bool jsonName = false,
  ]) {
    return entityFields(obj).where(test).map((e) => e.resolveName(jsonName));
  }

  /// Returns a [List] of fields names that matches [test].
  Iterable<String> fieldsNamesWhere(
    bool Function(FieldReflection<O, dynamic> f) test, [
    O? obj,
    bool jsonName = false,
  ]) {
    return fieldsWhere(test, obj).map((e) => e.resolveName(jsonName));
  }

  /// Returns a [List] of static fields [FieldReflection] that matches [test].
  Iterable<StaticFieldReflection<O, dynamic>> staticFieldsWhere(
    bool Function(StaticFieldReflection<O, dynamic> f) test,
  ) {
    return allStaticFields().where(test);
  }

  /// Returns a [ElementResolver] for a [FieldReflection] for a field with [fieldName].
  ElementResolver<FieldReflection<O, T>> fieldResolver<T>(String fieldName) =>
      ElementResolver<FieldReflection<O, T>>(() => field<T>(fieldName));

  /// Returns a [ElementResolver] for a [FieldReflection] for a static field with [fieldName].
  ElementResolver<StaticFieldReflection<O, T>> staticFieldResolver<T>(
    String fieldName,
  ) => ElementResolver<StaticFieldReflection<O, T>>(
    () => staticField<T>(fieldName),
  );

  /// Returns a `const` [List] of methods names.
  List<String> get methodsNames;

  List<MethodReflection<O, dynamic>>? _allMethodsNoObject;

  List<MethodReflection<O, dynamic>> _allMethodsNoObjectImpl() {
    var allMethodsNoObject = _allMethodsNoObject;
    if (allMethodsNoObject == null) {
      var staticInstance = getStaticInstance();
      _allMethodsNoObject = allMethodsNoObject =
          List<MethodReflection<O, dynamic>>.unmodifiable(
            staticInstance.methodsNames.map((e) => staticInstance.method(e)!),
          );
    }
    return allMethodsNoObject;
  }

  List<MethodReflection<O, dynamic>>? _allMethodsObject;

  List<MethodReflection<O, dynamic>> _allMethodsObjectImpl() {
    final obj = object;
    if (obj == null) {
      throw StateError("Null `object`");
    }
    return _allMethodsObject ??=
        List<MethodReflection<O, dynamic>>.unmodifiable(
          _allMethodsNoObjectImpl().map((e) => e.withObject(obj)),
        );
  }

  /// Returns a [List] with all methods [MethodReflection].
  List<MethodReflection<O, dynamic>> allMethods([O? obj]) {
    if (obj == null) {
      if (object != null) {
        return _allMethodsObjectImpl();
      } else {
        return _allMethodsNoObjectImpl();
      }
    } else if (identical(obj, object)) {
      return _allMethodsObjectImpl();
    }

    return _allMethodsNoObjectImpl().map((m) => m.withObject(obj)).toList();
  }

  /// Returns a `const` [List] of static methods names.
  List<String> get staticMethodsNames;

  List<StaticMethodReflection<O, dynamic>>? _allStaticMethods;

  /// Returns a [List] with all static methods [MethodReflection].
  List<StaticMethodReflection<O, dynamic>> allStaticMethods() =>
      _allStaticMethods ??=
          List<StaticMethodReflection<O, dynamic>>.unmodifiable(
            staticMethodsNames.map((e) => staticMethod(e)!),
          );

  /// The [MethodReflection]s without an object already built by [method], by
  /// method name. Used on the [getStaticInstance] (one per class).
  ///
  /// Created on first use, so only there: every `withObject` reflection
  /// (kept per object) would otherwise carry an empty map.
  Map<String, MethodReflection<O, dynamic>>? _methodsNoObjectCache;

  /// The [MethodReflection]s with this instance's [object], by method name:
  /// [_methodsNoObjectCache]'s ones `withObject(object)`. Created on first
  /// use (a reflection whose methods aren't looked up has none).
  Map<String, MethodReflection<O, dynamic>>? _methodsObjectCache;

  /// Returns a [MethodReflection] for [methodName], with the optional associated [obj].
  ///
  /// Built once per class by [methodImpl] (generated code) and cached; with
  /// this instance's [object], cached per instance. Code generated before
  /// `2.15.0` overrides this method instead.
  MethodReflection<O, R>? method<R>(String methodName, [O? obj]) {
    if (obj == null) {
      if (object != null) {
        return _methodObject<R>(methodName);
      } else {
        return _methodNoObject<R>(methodName);
      }
    } else if (identical(obj, object)) {
      return _methodObject<R>(methodName);
    }
    return _methodNoObject<R>(methodName)?.withObject(obj);
  }

  /// The [method] without an object: from [_methodsNoObjectCache] of the
  /// [getStaticInstance], built by [methodImpl] once.
  MethodReflection<O, R>? _methodNoObject<R>(String methodName) {
    var cache = getStaticInstance()._methodsNoObjectCache ??= {};
    var m = cache[methodName];
    if (m != null) return m as MethodReflection<O, R>;
    var m2 = methodImpl(methodName, null);
    if (m2 == null) return null;
    cache[methodName] = m2;
    return m2 as MethodReflection<O, R>;
  }

  /// The [method] with this instance's [object]: from [_methodsObjectCache],
  /// or [_methodNoObject] `withObject(object)`.
  MethodReflection<O, R>? _methodObject<R>(String methodName) {
    var m = _methodsObjectCache?[methodName];
    if (m != null) return m as MethodReflection<O, R>;
    var m2 = _methodNoObject<R>(methodName);
    if (m2 == null) return null;
    m2 = m2.withObject(object as O);
    (_methodsObjectCache ??= {})[methodName] = m2;
    return m2;
  }

  /// Builds the [MethodReflection] for [methodName] (with [obj], usually
  /// `null`), or `null` if the class has no such method. Implemented by the
  /// generated code (since `2.15.0`): called by [method], which caches it.
  @protected
  MethodReflection<O, dynamic>? methodImpl(String methodName, O? obj) => null;

  /// Returns a static [MethodReflection] for [methodName].
  StaticMethodReflection<O, R>? staticMethod<R>(String methodName);

  /// Returns a [List] of methods [MethodReflection] that matches [test].
  Iterable<MethodReflection<O, dynamic>> methodsWhere(
    bool Function(MethodReflection<O, dynamic> f) test, [
    O? obj,
  ]) {
    return allMethods(obj).where(test);
  }

  /// Returns a [List] of static methods [MethodReflection] that matches [test].
  Iterable<StaticMethodReflection<O, dynamic>> staticMethodsWhere(
    bool Function(StaticMethodReflection<O, dynamic> f) test,
  ) {
    return allStaticMethods().where(test);
  }

  /// Returns a [ElementResolver] for a [MethodReflection] for a method with [methodName].
  ElementResolver<MethodReflection<O, R>> methodResolver<R>(
    String methodName,
  ) => ElementResolver<MethodReflection<O, R>>(() => method<R>(methodName));

  /// Returns a [ElementResolver] for a [MethodReflection] for a static method with [methodName].
  ElementResolver<StaticMethodReflection<O, R>> staticMethodResolver<R>(
    String methodName,
  ) => ElementResolver<StaticMethodReflection<O, R>>(
    () => staticMethod<R>(methodName),
  );

  /// Returns the field value for [fieldName].
  T? getField<T>(String fieldName, [O? obj]) {
    if (obj != null && !identical(obj, object)) {
      // The field without an object (cached) read for [obj]: no
      // `FieldReflection` is allocated for [obj] (see `withObject`).
      var field = getStaticInstance().field<T>(fieldName);
      return field?.getFor(obj);
    }

    var field = this.field<T>(fieldName, obj);
    return field?.get();
  }

  /// Sets the field [value] for [fieldName].
  void setField<T>(String fieldName, T value, [O? obj]) {
    var field = this.field<T>(fieldName, obj);
    field?.set(value);
  }

  /// Returns the static field value for [fieldName].
  T? getStaticField<T>(String fieldName) {
    var field = staticField<T>(fieldName);
    return field?.get();
  }

  /// Sets the static field [value] for [fieldName].
  void setStaticField<T>(String fieldName, T value) {
    var field = staticField<T>(fieldName);
    return field?.set(value);
  }

  /// Returns a [Map] with [allFields] values.
  Map<String, dynamic> getFieldsValues(O? obj, {bool withHashCode = false});

  /// Returns a [Map] with [allFields] values without [JsonField.hidden].
  /// - Note that [JsonField.visible] is an alias to `JsonField(hidden: false)`.
  Map<String, dynamic> getJsonFieldsVisibleValues(
    O? obj, {
    bool withHashCode = false,
  }) => getFieldsValues(obj, withHashCode: withHashCode);

  /// Invokes the method for [methodName].
  R? invokeMethod<R>(
    String methodName,
    Iterable<Object?>? positionalArguments, [
    Map<Symbol, Object?>? namedArguments,
  ]) {
    var method = this.method(methodName);
    return method?.invoke(positionalArguments, namedArguments);
  }

  /// Invokes the method for [methodName] with the associated [object].
  R? invokeMethodWith<R>(
    String methodName,
    O object,
    Iterable<Object?>? positionalArguments, [
    Map<Symbol, Object?>? namedArguments,
  ]) {
    var method = this.method(methodName, object);
    return method?.invoke(positionalArguments, namedArguments);
  }

  /// Invokes the static method for [methodName].
  R? invokeStaticMethod<R>(
    String methodName,
    Iterable<Object?>? positionalArguments, [
    Map<Symbol, Object?>? namedArguments,
  ]) {
    var method = staticMethod(methodName);
    return method?.invoke(positionalArguments, namedArguments);
  }

  bool get hasMethodToJson;

  Object? callMethodToJson([O? obj]);

  /// Returns a JSON.
  /// If the class implements `toJson` calls it.
  ///
  /// - If [obj] is not provided, uses [object] as instance.
  @override
  Object? toJson([
    O? obj,
    JsonEncoder? jsonEncoder,
    bool duplicatedEntitiesAsID = false,
    bool? autoResetEntityCache,
  ]) {
    obj ??= object;
    if (obj == null) return null;

    if (hasMethodToJson) {
      var json = callMethodToJson(obj);

      if (jsonEncoder != null) {
        return jsonEncoder.toJson(
          json,
          duplicatedEntitiesAsID: duplicatedEntitiesAsID,
          autoResetEntityCache: autoResetEntityCache,
        );
      } else {
        return json;
      }
    }

    return toJsonFromFields(
      obj: obj,
      jsonEncoder: jsonEncoder,
      duplicatedEntitiesAsID: duplicatedEntitiesAsID,
      autoResetEntityCache: autoResetEntityCache,
    );
  }

  /// Returns a JSON [Map].
  /// If the class implements `toJson` calls it.
  ///
  /// - If [obj] is not provided, uses [object] as instance.
  @override
  Map<String, dynamic>? toJsonMap({
    O? obj,
    JsonEncoder? jsonEncoder,
    bool duplicatedEntitiesAsID = false,
    bool? autoResetEntityCache,
  }) {
    obj ??= object;
    if (obj == null) return null;

    if (hasMethodToJson) {
      var json = callMethodToJson(obj);

      if (jsonEncoder != null) {
        json = jsonEncoder.toJson(
          json,
          duplicatedEntitiesAsID: duplicatedEntitiesAsID,
          autoResetEntityCache: autoResetEntityCache,
        );
      }

      if (json is Map) {
        var map = json is Map<String, dynamic>
            ? json
            : json.map((key, value) => MapEntry('$key', value));
        return map;
      }
    }

    return toJsonFromFields(
      obj: obj,
      jsonEncoder: jsonEncoder,
      duplicatedEntitiesAsID: duplicatedEntitiesAsID,
      autoResetEntityCache: autoResetEntityCache,
    );
  }

  /// Returns a [Map] from [fieldsNames], calling [getField] for each one.
  /// See [toJsonFromFields] if you need a JSON [Map] (with valid JSON values).
  ///
  /// - If [obj] is not provided, uses [object] as instance.
  Map<String, dynamic> toMapFromFields([O? obj]) {
    obj ??= object;
    if (obj == null) {
      throw StateError("Null object!");
    }

    return _toMapFromFieldsImpl(obj);
  }

  Map<String, dynamic> _toMapFromFieldsImpl(O obj) {
    var entries = _entityFieldsNoObjectImpl().map((f) {
      var val = f.getFor(obj);
      var name = f.jsonName;
      return MapEntry(name, val);
    });

    var map = Map<String, dynamic>.fromEntries(entries);
    return map;
  }

  /// Returns a JSON [Map] from [fieldsNames], calling [getField] for each one.
  ///
  /// - If [obj] is not provided, uses [object] as instance.
  Map<String, dynamic> toJsonFromFields({
    O? obj,
    JsonEncoder? jsonEncoder,
    bool duplicatedEntitiesAsID = false,
    bool? autoResetEntityCache,
  }) {
    obj ??= object;
    if (obj == null) {
      throw StateError("Null object!");
    }

    var map = _toMapFromFieldsImpl(obj);

    jsonEncoder ??= JsonEncoder.defaultEncoder;
    return jsonEncoder.toJson(
      map,
      duplicatedEntitiesAsID: duplicatedEntitiesAsID,
      autoResetEntityCache: autoResetEntityCache,
    );
  }

  /// Returns a JSON encoded. See [toJson].
  @override
  String toJsonEncoded({
    O? obj,
    JsonEncoder? jsonEncoder,
    bool pretty = false,
    bool duplicatedEntitiesAsID = false,
  }) {
    obj ??= object;

    jsonEncoder ??= JsonEncoder.defaultEncoder;
    return jsonEncoder.encode(
      obj,
      pretty: pretty,
      duplicatedEntitiesAsID: duplicatedEntitiesAsID,
    );
  }

  /// Returns a class instance from [json].
  @override
  O fromJson(
    Object? json, {
    JsonDecoder? jsonDecoder,
    bool duplicatedEntitiesAsID = true,
    bool? autoResetEntityCache,
  }) {
    if (json == null) {
      throw StateError("Null JSON for class: $className");
    }

    if (json is Map) {
      var map = json is Map<String, Object?>
          ? json
          : json.map((k, v) => MapEntry(k.toString(), v));

      jsonDecoder ??= JsonDecoder.defaultDecoder;

      return jsonDecoder.fromJsonMap<O>(
        map,
        type: classType,
        duplicatedEntitiesAsID: duplicatedEntitiesAsID,
        autoResetEntityCache: autoResetEntityCache,
      );
    } else {
      throw StateError(
        "JSON needs to be a Map to decode a class (`$className`) object. JSON type: `${json.runtimeType}`",
      );
    }
  }

  /// Returns a class instance from [jsonEncoded].
  @override
  O fromJsonEncoded(String jsonEncoded) {
    return JsonDecoder.defaultDecoder.decode<O>(
      jsonEncoded,
      type: classType,
      duplicatedEntitiesAsID: true,
    );
  }

  static String? _defaultFieldNameResolver(
    String field,
    Map<String, Object?> map,
  ) {
    if (map.containsKey(field)) {
      return field;
    }

    String? field2 = field;

    if (field.startsWith('_')) {
      field2 = field.substring(1);
      if (map.containsKey(field2)) {
        return field2;
      }
    }

    for (var k in map.keys) {
      if (equalsIgnoreAsciiCase(k, field2)) {
        return k;
      }
    }

    // Non matching fields should return `null` (field not present):
    return null;
  }

  /// The [FieldNameResolver] of [createInstanceFromMap] with `exactKeys`.
  static String? _exactFieldNameResolver(
    String field,
    Map<String, Object?> map,
  ) => map.containsKey(field) ? field : null;

  /// Creates an instance with the constructor with [constructorName]
  /// using [map] entries as parameters.
  O? createInstanceWithConstructorByName(
    String constructorName,
    Map<String, dynamic> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
  }) {
    var constructor = this.constructor(constructorName);

    if (constructor == null) return null;

    return createInstanceWithConstructor(
      constructor,
      map,
      fieldNameResolver: fieldNameResolver,
      fieldValueResolver: fieldValueResolver,
    );
  }

  /// Creates an instance with the constructor returned by [getBestConstructorForMap],
  /// using [map] entries as parameters.
  /// - Throws [UnresolvedParameterError] when it's its impossible to call any
  ///   constructor due to unresolved parameters.
  /// - Throws any error thrown by a constructor invocation.
  ///
  /// See [createInstanceWithConstructors].
  O? createInstanceWithBestConstructor(
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    bool? allowEmptyConstructors,
    bool? allowOptionalOnlyConstructors,
  }) {
    allowOptionalOnlyConstructors ??= map.isEmpty;
    allowEmptyConstructors ??= map.isEmpty;

    var constructors = getBestConstructorsForMap(
      map,
      fieldNameResolver: fieldNameResolver,
      fieldValueResolver: fieldValueResolver,
      allowEmptyConstructors: allowEmptyConstructors,
      allowOptionalOnlyConstructors: allowOptionalOnlyConstructors,
    );

    return createInstanceWithConstructors(
      constructors,
      map,
      fieldNameResolver: fieldNameResolver,
      fieldValueResolver: fieldValueResolver,
    );
  }

  /// Creates an instance with one of the [constructors],
  /// using [map] entries as parameters.
  /// - Throws [UnresolvedParameterError] when it's its impossible to call any
  ///   constructor due to unresolved parameters.
  /// - Throws any error thrown by a constructor invocation.
  ///
  /// See [createInstanceWithBestConstructor].
  O? createInstanceWithConstructors(
    List<ConstructorReflection<O>> constructors,
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
  }) {
    final length = constructors.length;

    if (length == 0) {
      return null;
    } else if (length == 1) {
      return _createInstanceWithConstructorImpl(
        constructors.first,
        map,
        fieldNameResolver: fieldNameResolver,
        fieldValueResolver: fieldValueResolver,
      );
    } else if (constructors is ListSortedByUsage<ConstructorReflection<O>>) {
      var sorted = constructors.sortedByUsage();
      var ret = _createInstanceWithConstructorsImpl(
        sorted,
        map,
        fieldNameResolver: fieldNameResolver,
        fieldValueResolver: fieldValueResolver,
      );
      if (ret != null) {
        constructors.notifyUsage(ret.$1);
        return ret.$2;
      }
      return null;
    } else {
      var ret = _createInstanceWithConstructorsImpl(
        constructors,
        map,
        fieldNameResolver: fieldNameResolver,
        fieldValueResolver: fieldValueResolver,
      );
      return ret?.$2;
    }
  }

  /// The direct call of [constructor] already tried (see
  /// [_createInstanceFromMapDirect]):
  /// - [directError]: its error, reported without calling it again.
  /// - [directUnresolved]: its arguments couldn't be built: the
  ///   `MethodInvocation` path is taken (without building them again).
  O? _createInstanceWithConstructorImpl(
    ConstructorReflection<O> constructor,
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    (Object, StackTrace)? directError,
    bool directUnresolved = false,
  }) {
    // Created only on an error:
    List<List>? invocationErrors;

    void catchInvokeError(
      ConstructorReflection constructor,
      MethodInvocation methodInvocation,
      Map<String, dynamic> map,
      Object? error,
    ) {
      (invocationErrors ??= <List>[]).add([
        constructor,
        methodInvocation,
        map,
        error,
      ]);
    }

    try {
      var o = _createInstanceWithConstructor(
        constructor,
        map,
        fieldNameResolver,
        fieldValueResolver,
        catchInvokeError,
        directError,
        directUnresolved,
      );

      if (o != null) {
        return o;
      }
    } on UnresolvedParameterError catch (e) {
      _showInvokeError(0, constructor, null, map, e);
      rethrow;
    }

    var errors = invocationErrors;
    if (errors != null && errors.isNotEmpty) {
      _throwInvocationError(errors);
    }

    return null;
  }

  (ConstructorReflection<O>, O?)? _createInstanceWithConstructorsImpl(
    List<ConstructorReflection<O>> constructors,
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
  }) {
    if (constructors.isEmpty) return null;

    var invocationErrors = <List>[];

    void catchInvokeError(
      ConstructorReflection constructor,
      MethodInvocation methodInvocation,
      Map<String, dynamic> map,
      Object? error,
    ) {
      invocationErrors.add([constructor, methodInvocation, map, error]);
    }

    for (var c in constructors) {
      try {
        var o = createInstanceWithConstructor(
          c,
          map,
          fieldNameResolver: fieldNameResolver,
          fieldValueResolver: fieldValueResolver,
          onInvocationError: catchInvokeError,
        );

        if (o != null) {
          return (c, o);
        }
      } on UnresolvedParameterError catch (e) {
        invocationErrors.add([c, null, map, e]);
      }
    }

    if (invocationErrors.isNotEmpty) {
      _throwInvocationError(invocationErrors);
    }

    return null;
  }

  Never _throwInvocationError(List<List<dynamic>> invocationErrors) {
    for (var i = 0; i < invocationErrors.length; ++i) {
      var args = invocationErrors[i];
      _showInvokeError(i, args[0], args[1], args[2], args[3]);
    }

    var mainInvocationError = invocationErrors.firstWhereOrNull(
      (e) => e[3] is! UnresolvedParameterError,
    );

    mainInvocationError ??= invocationErrors.first;

    var error = mainInvocationError[3];
    throw error;
  }

  void _showInvokeError(
    int i,
    ConstructorReflection constructor,
    MethodInvocation? methodInvocation,
    Map<String, dynamic> map,
    Object? error,
  ) {
    var stack = error is Error ? error.stackTrace : StackTrace.current;

    var info = [
      '  - constructor: $constructor',
      '  - map: $map',
      if (methodInvocation != null) '  - methodInvocation: $methodInvocation',
      if (error != null) '  - error: $error',
    ].join('\n');

    print('Error invoking[$i]>\n$info');
    print(stack);
  }

  /// Creates an instance with [constructor] using [map] entries as parameters.
  ///
  /// A [ConstructorReflection.canInvokeFromResolvedMap] constructor is called
  /// straight from [map] (see [ConstructorReflection.invoker]): with the
  /// [map] values as they are, or revived by [fieldValueResolver]. Values the
  /// [fieldValueResolver] can't resolve take the [MethodInvocation] path,
  /// which resolves them again (e.g. with entities cached meanwhile).
  O? createInstanceWithConstructor(
    ConstructorReflection<O> constructor,
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    OnConstructorInvocationError? onInvocationError,
  }) => _createInstanceWithConstructor(
    constructor,
    map,
    fieldNameResolver,
    fieldValueResolver,
    onInvocationError,
    null,
    false,
  );

  /// [createInstanceWithConstructor], with the direct call of [constructor]
  /// already tried (see [_createInstanceFromMapDirect]):
  /// - [directError]: the error of that call, with these arguments. It's
  ///   reported as the error of a direct call made here, without calling
  ///   [constructor] again.
  /// - [directUnresolved]: its arguments couldn't be built (e.g. an
  ///   unresolved value): the `MethodInvocation` path is taken, without
  ///   building them (and calling a `fieldValueResolver`) again.
  O? _createInstanceWithConstructor(
    ConstructorReflection<O> constructor,
    Map<String, Object?> map,
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    OnConstructorInvocationError? onInvocationError,
    (Object, StackTrace)? directError,
    bool directUnresolved,
  ) {
    if (directError == null &&
        !directUnresolved &&
        constructor.canInvokeFromResolvedMap) {
      var args = ConstructorReflection._directArguments(
        constructor,
        map,
        fieldNameResolver,
        fieldValueResolver,
      );

      if (args != null) {
        try {
          return constructor.invoker!(args);
        } catch (e, s) {
          // Reported below, as the `MethodInvocation` path reports its first
          // call, which would get the same arguments (it isn't called again).
          directError = (e, s);
        }
      }
    }

    var usesJsonNameAlias = hasJsonNameAlias;

    var methodInvocation = constructor.methodInvocationFromMap(
      map,
      reviver: fieldValueResolver,
      nameResolver: fieldNameResolver,
      jsonName: usesJsonNameAlias,
    );

    Object error;
    StackTrace stackTrace;

    if (directError != null) {
      (error, stackTrace) = directError;
    } else {
      try {
        var o = constructor.invokeWith(methodInvocation);
        return o;
      } catch (e, s) {
        error = e;
        stackTrace = s;
      }
    }

    // Tries a second parameter resolution if some value was resolved.
    // This will allow use of the current cached entities in a `JsonEntityCache`
    // (if used by `fieldValueResolver`).
    var map2 = methodInvocation.parametersToMap();

    if (!DeepCollectionEquality().equals(map, map2)) {
      var methodInvocation2 = constructor.methodInvocationFromMap(
        map2,
        reviver: fieldValueResolver,
        nameResolver: fieldNameResolver,
        jsonName: usesJsonNameAlias,
      );

      try {
        var o = constructor.invokeWith(methodInvocation2);
        return o;
      } catch (e2) {
        if (onInvocationError != null) {
          onInvocationError(constructor, methodInvocation2, map2, e2);
        } else {
          rethrow;
        }
      }
    } else {
      if (onInvocationError != null) {
        onInvocationError(constructor, methodInvocation, map, error);
      } else {
        Error.throwWithStackTrace(error, stackTrace);
      }
    }

    return null;
  }

  Map<_KeyParametersNames, List<ConstructorReflection<O>>>?
  _getBestConstructorForMapCache;

  /// The last [getBestConstructorsForMap] lookup: maps of the same shape
  /// (e.g. rows of one query) repeat it, and a positional compare of its
  /// parameters is cheaper than a [_getBestConstructorForMapCache] lookup.
  _KeyParametersNames? _lastBestConstructorsForMapKey;
  List<ConstructorReflection<O>>? _lastBestConstructorsForMap;

  /// The map shape of the last [getBestConstructorsForMap] lookup: the same
  /// shape again (see [_resolveFieldsNamesShape]) skips comparing its
  /// parameters.
  _MapFieldsNames? _lastBestConstructorsForMapShape;

  /// Returns the best constructor to instantiate with [map] entries.
  ///
  /// See [getBestConstructorsForMap].
  ConstructorReflection<O>? getBestConstructorForMap(
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    bool allowEmptyConstructors = true,
    bool allowOptionalOnlyConstructors = true,
  }) {
    var constructors = getBestConstructorsForMap(
      map,
      fieldNameResolver: fieldNameResolver,
      fieldValueResolver: fieldValueResolver,
      allowEmptyConstructors: allowEmptyConstructors,
      allowOptionalOnlyConstructors: allowOptionalOnlyConstructors,
    );
    return constructors.firstOrNull;
  }

  /// Returns an unmodifiable [List] of the best constructors to instantiate with [map] entries.
  List<ConstructorReflection<O>> getBestConstructorsForMap(
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    bool allowEmptyConstructors = true,
    bool allowOptionalOnlyConstructors = true,
  }) {
    fieldNameResolver ??= _defaultFieldNameResolver;

    var resolution = _resolveFieldsNamesShape(fieldNameResolver, map);

    var staticInstance = getStaticInstance();

    // The same shape as the last lookup: the same constructors.
    if (identical(
          resolution,
          staticInstance._lastBestConstructorsForMapShape,
        ) &&
        staticInstance._lastBestConstructorsForMapKey!.equalsOptions(
          allowEmptyConstructors,
          allowOptionalOnlyConstructors,
        )) {
      return staticInstance._lastBestConstructorsForMap!;
    }

    // Not modified: `key` below gets a copy, as `putIfAbsent` may sort it.
    var presentParameters = resolution.presentParameters;

    var lastKey = staticInstance._lastBestConstructorsForMapKey;
    if (lastKey != null &&
        lastKey.equalsInOrder(
          presentParameters,
          allowEmptyConstructors,
          allowOptionalOnlyConstructors,
        )) {
      staticInstance._lastBestConstructorsForMapShape = resolution;
      return staticInstance._lastBestConstructorsForMap!;
    }

    // `putIfAbsent` may sort `key`, so it has its own copy:
    var key = _KeyParametersNames(
      presentParameters.toList(),
      allowEmptyConstructors,
      allowOptionalOnlyConstructors,
    );

    var cache = staticInstance._getBestConstructorForMapCache ??=
        <_KeyParametersNames, List<ConstructorReflection<O>>>{};

    // The last lookup keeps the parameters in the order they came in:
    var keyInOrder = _KeyParametersNames(
      presentParameters,
      allowEmptyConstructors,
      allowOptionalOnlyConstructors,
    );

    var constructors = cache.putIfAbsent(key, () {
      key.sort();

      // Sorted, as `key`:
      var sortedParameters = key._fields;

      List<ConstructorReflection<O>> list;
      if (hasJsonNameAlias) {
        list = _getBestConstructorsForMapImpl(
          sortedParameters,
          allowEmptyConstructors,
          allowOptionalOnlyConstructors,
          true,
        );
        if (list.isEmpty) {
          list = _getBestConstructorsForMapImpl(
            sortedParameters,
            allowEmptyConstructors,
            allowOptionalOnlyConstructors,
            false,
          );
        }
      } else {
        list = _getBestConstructorsForMapImpl(
          sortedParameters,
          allowEmptyConstructors,
          allowOptionalOnlyConstructors,
          false,
        );
      }

      return list.length > 1
          ? ListSortedByUsage<ConstructorReflection<O>>(list)
          : UnmodifiableListView(list);
    });

    staticInstance._lastBestConstructorsForMapKey = keyInOrder;
    staticInstance._lastBestConstructorsForMap = constructors;
    staticInstance._lastBestConstructorsForMapShape = resolution;

    return constructors;
  }

  List<ConstructorReflection<O>> _getBestConstructorsForMapImpl(
    List<String> presentParameters,
    bool allowEmptyConstructors,
    bool allowOptionalOnlyConstructors,
    bool jsonName,
  ) {
    var fieldsNotPresent = entityFieldsNamesWhere(
      (f) => !presentParameters.containsIgnoreCase(f.resolveName(jsonName)),
      null,
      jsonName,
    ).toList();

    var fieldsRequired = entityFieldsNamesWhere(
      (f) => !f.hasSetter,
      null,
      jsonName,
    ).toList();

    var fieldsOptional = entityFieldsNamesWhere(
      (f) => !fieldsRequired.contains(f.resolveName(jsonName)),
      null,
      jsonName,
    ).toList();

    var constructors = getBestConstructorsFor(
      requiredParameters: fieldsRequired,
      optionalParameters: fieldsOptional,
      nullableParameters: fieldsNotPresent,
      presentParameters: presentParameters,
      allowEmptyConstructors: allowEmptyConstructors,
      allowOptionalOnlyConstructors: allowOptionalOnlyConstructors,
      jsonName: jsonName,
    );

    if (constructors.isEmpty && fieldsRequired.isNotEmpty) {
      constructors = getBestConstructorsFor(
        optionalParameters: fieldsOptional,
        nullableParameters: fieldsNotPresent,
        presentParameters: presentParameters,
        allowEmptyConstructors: allowEmptyConstructors,
        allowOptionalOnlyConstructors: allowOptionalOnlyConstructors,
        jsonName: jsonName,
      );
    }

    if (constructors.isEmpty && fieldsNotPresent.isNotEmpty) {
      constructors = getBestConstructorsFor(
        optionalParameters: fieldsOptional,
        presentParameters: presentParameters,
        allowEmptyConstructors: allowEmptyConstructors,
        allowOptionalOnlyConstructors: allowOptionalOnlyConstructors,
        jsonName: jsonName,
      );
    }

    return constructors;
  }

  /// Creates an instance using [map] entries as fields and constructor
  /// parameters.
  ///
  /// - [fieldNameResolver]: resolves a field or parameter name to a [map] key.
  ///   Defaults to an exact match, then without a leading `_`, then
  ///   ignoring case.
  /// - [fieldValueResolver]: resolves a [map] value to a field or parameter
  ///   type.
  /// - [valuesResolved]: when `true`, [map] values already have the types of
  ///   their fields and parameters, so [fieldValueResolver] is ignored. Without
  ///   a [fieldValueResolver], constructors generated by `2.12.0`+ are called
  ///   directly from [map] (see [ConstructorReflection.invoker]).
  /// - [exactKeys]: when `true`, [map] keys are the exact names of the fields
  ///   and parameters: [fieldNameResolver] is ignored, and keys that only
  ///   match ignoring case (or a leading `_`) aren't used.
  O? createInstanceFromMap(
    Map<String, Object?> map, {
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    bool valuesResolved = false,
    bool exactKeys = false,
  }) {
    if (exactKeys) {
      fieldNameResolver = _exactFieldNameResolver;
    } else {
      fieldNameResolver ??= _defaultFieldNameResolver;
    }

    if (valuesResolved) {
      fieldValueResolver = null;
    }

    if (hasJsonConstructor) {
      if (hasJsonConstructorMandatory) {
        return createInstanceWithConstructors(
          jsonConstructorsMandatory,
          map,
          fieldNameResolver: fieldNameResolver,
          fieldValueResolver: fieldValueResolver,
        );
      } else {
        var o = createInstanceWithConstructors(
          jsonConstructors,
          map,
          fieldNameResolver: fieldNameResolver,
          fieldValueResolver: fieldValueResolver,
        );
        if (o != null) return o;
      }
    }

    // Empty constructors only when the fields can't be set (and only for an
    // empty `map`): otherwise the fields are set below.
    final allowEmptyConstructors =
        (hasFieldWithoutSetter || !canCreateInstanceWithoutArguments) &&
        map.isEmpty;

    var constructed = _createInstanceFromMapDirect(
      this,
      map,
      fieldNameResolver,
      fieldValueResolver,
      allowEmptyConstructors,
    );

    if (identical(constructed, _notDirect)) {
      constructed = createInstanceWithBestConstructor(
        map,
        fieldNameResolver: fieldNameResolver,
        fieldValueResolver: fieldValueResolver,
        allowEmptyConstructors: allowEmptyConstructors,
        allowOptionalOnlyConstructors: true,
      );
    }

    if (constructed != null) return constructed as O;

    // `class.field` to `map.key`:
    var shape = _resolveFieldsNamesShape(fieldNameResolver, map);

    var hasUnusedFieldInMap = shape.fields.length < map.length;

    // In some fields won't be used by the constructor it indicates that
    // this is not a complete constructor for the data:
    if (hasUnusedFieldInMap) {
      return null;
    }

    var o = createInstance();
    if (o == null) return null;

    // The fields without an object, set with `setFor`, so no
    // `FieldReflection` is allocated per field and instance. Kept with the
    // [map] shape, as their keys:
    var fieldsToSet = shape.fieldsToSet(this);
    var keysToSet = shape.keysToSet!;

    for (var i = 0; i < fieldsToSet.length; ++i) {
      var field = fieldsToSet[i];
      var key = keysToSet[i];
      var f = field.name;

      var val = map[key];

      if (fieldValueResolver != null) {
        val = fieldValueResolver(key, val, field.type);
      }

      if (val != null) {
        if (field.isFinal) {
          throw StateError(
            "Can't create instance from `Map` due final field `$f`. $key = $val",
          );
        }

        if (field.hasSetter) {
          field.setFor(o, val);
        }
      } else if (field.nullable) {
        if (field.hasSetter) {
          field.setNullableFor(o, null);
        }
      }
    }

    return o;
  }

  /// Returns `true` if all [fields] can be set using [setField].
  bool canSetFields(List<String> fields) {
    for (var f in fields) {
      var field = this.field(f);
      if (field == null || field.isFinal || !field.hasSetter) {
        return false;
      }
    }
    return true;
  }

  /// The last [_resolveFieldsNamesShape] result.
  _MapFieldsNames? _lastFieldsNames;

  /// Resolves [fieldsNames] to [map] keys with [fieldNameResolver].
  ///
  /// A [FieldNameResolver] resolves a field from the [map] keys, so maps with
  /// the same keys, in the same order (e.g. the JSON objects of one entity
  /// type), resolve the same: the last resolution is reused for them, while
  /// the same [fieldNameResolver] is used.
  _MapFieldsNames _resolveFieldsNamesShape(
    FieldNameResolver fieldNameResolver,
    Map<String, Object?> map,
  ) => _fieldsNamesShape(this, fieldNameResolver, map);

  /// [_resolveFieldsNamesShape] of [classReflection]. Static, as the other
  /// helpers of [_createInstanceFromMapDirect].
  static _MapFieldsNames _fieldsNamesShape(
    ClassReflection classReflection,
    FieldNameResolver fieldNameResolver,
    Map<String, Object?> map,
  ) {
    var staticInstance = classReflection.getStaticInstance();

    var last = staticInstance._lastFieldsNames;
    if (last != null &&
        _MapFieldsNames._isSameShape(last, fieldNameResolver, map)) {
      return last;
    }

    var resolved = <String, String>{};
    for (var f in classReflection.fieldsNames) {
      var f2 = fieldNameResolver(f, map);
      if (f2 != null) resolved[f] = f2;
    }

    return staticInstance._lastFieldsNames = _MapFieldsNames(
      fieldNameResolver,
      map.keys.toList(growable: false),
      resolved,
    );
  }

  /// Not handled by [_createInstanceFromMapDirect].
  static final Object _notDirect = Object();

  /// The common path of [createInstanceFromMap], with fewer calls: when
  /// [map] has the shape of the last [getBestConstructorsForMap] lookup (with
  /// the same options), its constructors are reused, and a single
  /// [ConstructorReflection.canInvokeFromResolvedMap] one is called directly.
  ///
  /// It's the same as [createInstanceWithBestConstructor] (with
  /// `allowOptionalOnlyConstructors`), and returns [_notDirect] for anything
  /// else (left to it). A constructor error is reported as that path reports
  /// it (without calling the constructor again), and arguments that can't be
  /// built directly (e.g. an unresolved value) take its `MethodInvocation`
  /// path (without building them again).
  ///
  /// Static (and its helpers): compiled to JavaScript, a static function
  /// doesn't check its parameters types on each call, as an instance method
  /// does (without `--omit-implicit-checks`).
  static Object? _createInstanceFromMapDirect<O>(
    ClassReflection<O> classReflection,
    Map<String, Object?> map,
    FieldNameResolver fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
    bool allowEmptyConstructors,
  ) {
    final staticInstance = classReflection.getStaticInstance();

    final shape = staticInstance._lastBestConstructorsForMapShape;
    if (shape == null ||
        !staticInstance._lastBestConstructorsForMapKey!.equalsOptions(
          allowEmptyConstructors,
          true,
        ) ||
        !_MapFieldsNames._isSameShape(shape, fieldNameResolver, map)) {
      return _notDirect;
    }

    final constructors = staticInstance._lastBestConstructorsForMap!;

    final length = constructors.length;
    if (length == 0) {
      // As `createInstanceWithConstructors`:
      return null;
    } else if (length > 1) {
      return _notDirect;
    }

    final constructor = constructors.first;
    if (!constructor.canInvokeFromResolvedMap) return _notDirect;

    final args = ConstructorReflection._directArguments(
      constructor,
      map,
      fieldNameResolver,
      fieldValueResolver,
    );

    if (args == null) {
      // The `MethodInvocation` path, as `createInstanceWithBestConstructor`
      // would take it, without building the arguments again:
      return classReflection._createInstanceWithConstructorImpl(
        constructor,
        map,
        fieldNameResolver: fieldNameResolver,
        fieldValueResolver: fieldValueResolver,
        directUnresolved: true,
      );
    }

    try {
      return constructor.invoker!(args);
    } catch (e, s) {
      return classReflection._createInstanceWithConstructorImpl(
        constructor,
        map,
        fieldNameResolver: fieldNameResolver,
        fieldValueResolver: fieldValueResolver,
        directError: (e, s),
      );
    }
  }

  @override
  int compareTo(ClassReflection other) {
    var cmp = reflectionLevel.compareTo(other.reflectionLevel);
    if (cmp == 0) {
      cmp = className.compareTo(other.className);
    }
    return cmp;
  }

  @override
  String toString() {
    return 'ClassReflection{ class: $className }${object != null ? '<$object>' : ''}';
  }

  /// Dispose internal caches.
  void disposeCache() {
    var staticInstance = getStaticInstance();
    staticInstance._getBestConstructorForMapCache?.clear();
    staticInstance._lastBestConstructorsForMapKey = null;
    staticInstance._lastBestConstructorsForMap = null;
    staticInstance._lastBestConstructorsForMapShape = null;
    staticInstance._lastFieldsNames = null;
  }
}

/// The fields of a class resolved to the keys of a map (by a
/// [FieldNameResolver]), for maps of the same shape: the same [keys], in the
/// same order.
class _MapFieldsNames {
  final FieldNameResolver resolver;

  /// The map keys, in order.
  final List<String> keys;

  /// Field name to map key. Shared: must not be modified.
  final Map<String, String> fields;

  _MapFieldsNames(this.resolver, this.keys, this.fields);

  /// `true` if [map] has the same [keys] of [shape], in the same order, and
  /// the same [resolver]. Static (see
  /// [ClassReflection._createInstanceFromMapDirect]).
  static bool _isSameShape(
    _MapFieldsNames shape,
    FieldNameResolver resolver,
    Map<String, Object?> map,
  ) {
    if (!identical(resolver, shape.resolver)) return false;

    final keys = shape.keys;
    final length = keys.length;
    if (map.length != length) return false;

    var i = 0;
    for (final k in map.keys) {
      final k2 = keys[i++];
      if (!identical(k, k2) && k != k2) return false;
    }

    return true;
  }

  List<FieldReflection>? _fieldsToSet;
  List<String>? _keysToSet;

  /// The fields (without an object) of [classReflection] — the class of
  /// this shape — present in [fields], in [ClassReflection.fieldsNames] order.
  /// Their map keys are in [keysToSet], at the same indexes.
  List<FieldReflection> fieldsToSet(ClassReflection classReflection) {
    var fieldsToSet = _fieldsToSet;
    if (fieldsToSet != null) return fieldsToSet;

    var staticInstance = classReflection.getStaticInstance();

    var list = <FieldReflection>[];
    var keys = <String>[];

    for (var f in classReflection.fieldsNames) {
      var key = fields[f];
      if (key == null) continue;
      list.add(staticInstance.field(f)!);
      keys.add(key);
    }

    _keysToSet = List<String>.unmodifiable(keys);
    return _fieldsToSet = List<FieldReflection>.unmodifiable(list);
  }

  /// The map keys of [fieldsToSet] (set by it).
  List<String>? get keysToSet => _keysToSet;

  List<String>? _presentParameters;

  /// The resolved fields, then the map keys that resolve to no field.
  /// Shared: must not be modified.
  List<String> get presentParameters =>
      _presentParameters ??= _computePresentParameters();

  List<String> _computePresentParameters() {
    var presentFields = fields.keys;

    if (keys.length > fields.length) {
      var mapUsedKeys = fields.values.toList();
      var mapUnusedKeys = keys.where((k) => !mapUsedKeys.contains(k));
      return List<String>.unmodifiable([...presentFields, ...mapUnusedKeys]);
    } else {
      return List<String>.unmodifiable(presentFields);
    }
  }
}

class _KeyParametersNames {
  final List<String> _fields;
  final bool _allowEmptyConstructors;
  final bool _allowOptionalOnlyConstructors;

  _KeyParametersNames(
    this._fields,
    this._allowEmptyConstructors,
    this._allowOptionalOnlyConstructors,
  );

  bool _sorted = false;

  void sort() {
    _fields.sort();
    _sorted = true;
  }

  /// `true` if this key has the same constructor options.
  bool equalsOptions(
    bool allowEmptyConstructors,
    bool allowOptionalOnlyConstructors,
  ) =>
      _allowEmptyConstructors == allowEmptyConstructors &&
      _allowOptionalOnlyConstructors == allowOptionalOnlyConstructors;

  /// `true` if [fields] are the same as this key's fields, in the same order.
  bool equalsInOrder(
    List<String> fields,
    bool allowEmptyConstructors,
    bool allowOptionalOnlyConstructors,
  ) {
    if (_allowEmptyConstructors != allowEmptyConstructors ||
        _allowOptionalOnlyConstructors != allowOptionalOnlyConstructors) {
      return false;
    }

    var myFields = _fields;
    var length = myFields.length;
    if (fields.length != length) return false;

    for (var i = 0; i < length; ++i) {
      var f1 = myFields[i];
      var f2 = fields[i];
      if (!identical(f1, f2) && f1 != f2) return false;
    }

    return true;
  }

  bool equalsFields(_KeyParametersNames other) {
    if (_sorted) {
      return _equalsFieldsImpl(other);
    } else if (other._sorted) {
      return other._equalsFieldsImpl(this);
    } else {
      throw StateError('One of the instances should be sorted');
    }
  }

  bool _equalsFieldsImpl(_KeyParametersNames other) {
    assert(_sorted);

    var length = _fields.length;

    var otherFields = other._fields;
    if (otherFields.length != length) return false;

    if (other._sorted) {
      var fields = _fields;

      for (var i = 0; i < length; ++i) {
        var o1 = fields[i];
        var o2 = otherFields[i];
        if (o1 != o2) return false;
      }

      return true;
    } else {
      var otherSorted = true;

      for (var i = 0; i < length; ++i) {
        var o = otherFields[i];
        var idx = binarySearch(_fields, o);
        if (idx < 0) return false;
        if (i != idx) {
          otherSorted = false;
        }
      }

      other._sorted = otherSorted;
      return true;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _KeyParametersNames &&
          runtimeType == other.runtimeType &&
          _allowEmptyConstructors == other._allowEmptyConstructors &&
          _allowOptionalOnlyConstructors ==
              other._allowOptionalOnlyConstructors &&
          equalsFields(other);

  // The fields can be sorted after the key is built (see [sort]), so the hash
  // has to be order independent: an unordered hash of the field names, so
  // keys with the same number of fields don't all collide.
  @override
  int get hashCode => Object.hash(
    _allowEmptyConstructors,
    _allowOptionalOnlyConstructors,
    Object.hashAllUnordered(_fields),
  );
}

/// A simple element of type [T] [resolver].
class ElementResolver<T> {
  final T? Function() resolver;

  ElementResolver(this.resolver);

  bool _resolved = false;

  /// Returns `true` if the element is resolved.
  bool get isResolved => _resolved;

  T? _element;

  /// Returns the last resolved element [T].
  T? get() {
    if (!_resolved) {
      _element = resolver();
      _resolved = true;
    }
    return _element;
  }

  /// Resets, clearing resolved element.
  void reset() {
    _resolved = false;
    _element = null;
  }
}

/// Base for element reflection.
abstract class ElementReflection<O> {
  /// The [ClassReflection] of this element.
  final ClassReflection<O> classReflection;

  /// The [Type] that declared this element.
  final Type declaringType;

  /// Returns `true` if this element is static.
  bool get isStatic;

  ElementReflection(this.classReflection, this.declaringType);

  /// Returns the class name of this element.
  String get className => classReflection.className;
}

const List<Object> _annotationsEmpty = <Object>[];

final List<ParameterReflection> _parametersEmpty =
    List<ParameterReflection>.unmodifiable(<ParameterReflection>[]);

final Map<String, ParameterReflection> _namedParametersEmpty =
    Map<String, ParameterReflection>.unmodifiable(
      <String, ParameterReflection>{},
    );

/// A parameter reflection, used method arguments or class fields.
class ParameterReflection {
  /// The [Type] of the parameter.
  final TypeReflection type;

  /// The name of the parameter.
  final String name;

  /// `true` if this parameter can be `null`.
  final bool nullable;

  /// `true` if this parameter is required.
  /// - Normal parameters: `true`.
  /// - Optional parameters: `false`.
  /// - Named parameters: `true` if declared as `required`.
  /// - Fields: `true` if is NOT [nullable].
  final bool required;

  /// The default value of this parameter.
  ///
  /// Only exists for optional and named parameters.
  final Object? defaultValue;

  final List<Object>? _annotations;

  /// The parameter annotations.
  List<Object>? get annotations => _annotations != null
      ? UnmodifiableListView<Object>(_annotations)
      : _annotationsEmpty;

  const ParameterReflection(
    this.type,
    this.name,
    this.nullable,
    this.required, [
    this.defaultValue,
    this._annotations,
  ]);

  /// Returns `true` if [defaultValue] is NOT `null`.
  bool get hasDefaultValue => defaultValue != null;

  /// Returns the [JsonAnnotation] of this field/parameter.
  ///
  /// See [JsonField] and [JsonFieldAlias].
  List<JsonAnnotation> get jsonAnnotations =>
      _annotations?.whereType<JsonAnnotation>().toList() ?? <JsonAnnotation>[];

  /// Returns the [JsonFieldAlias] of this field/parameter.
  List<JsonFieldAlias> get jsonFieldAliasAnnotations =>
      jsonAnnotations.whereType<JsonFieldAlias>().toList();

  /// Returns the [JsonFieldAlias] alias name or the declared [name] of this field/parameter.
  String get jsonName => jsonFieldAliasAnnotations.alias ?? name;

  /// Returns `true` if this field/parameter has a [JsonFieldAlias] with a valid name.
  bool get hasJsonNameAlias => jsonFieldAliasAnnotations.alias != null;

  /// Resolves to [name] or to [jsonName].
  String resolveName(bool jsonName) => jsonName ? this.jsonName : name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParameterReflection &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          name == other.name &&
          nullable == other.nullable &&
          required == other.required;

  @override
  int get hashCode =>
      type.hashCode ^ name.hashCode ^ nullable.hashCode ^ required.hashCode;

  @override
  String toString() {
    return 'ParameterReflection{type: $type${nullable ? '?' : ''}, name: $name${required ? ', required' : ''}}';
  }
}

/// Dart [Type] reflection.
class TypeReflection<T> {
  static const TypeReflection<Object> tObject = TypeReflection(Object);
  static const TypeReflection<dynamic> tDynamic = TypeReflection(dynamic);
  static final TypeReflection<void> tVoid = TypeReflection.from(TypeInfo.tVoid);
  static const TypeReflection<String> tString = TypeReflection(String);
  static const TypeReflection<double> tDouble = TypeReflection(double);
  static const TypeReflection<int> tInt = TypeReflection(int);
  static const TypeReflection<num> tNum = TypeReflection(num);
  static const TypeReflection<bool> tBool = TypeReflection(bool);
  static const TypeReflection<BigInt> tBigInt = TypeReflection(BigInt);
  static const TypeReflection<List> tList = TypeReflection(List);
  static const TypeReflection<Map> tMap = TypeReflection(Map);
  static const TypeReflection<Set> tSet = TypeReflection(Set);
  static const TypeReflection<Future> tFuture = TypeReflection(Future);
  static const TypeReflection<FutureOr> tFutureOr = TypeReflection(FutureOr);
  static const TypeReflection<Function> tFunction = TypeReflection(Function);

  static const TypeReflection<List<Object>> tListObject = TypeReflection(List, [
    TypeInfo.tObject,
  ]);
  static const TypeReflection<List<dynamic>> tListDynamic = TypeReflection(
    List,
    [TypeInfo.tDynamic],
  );
  static const TypeReflection<List<String>> tListString = TypeReflection(List, [
    TypeInfo.tString,
  ]);
  static const TypeReflection<List<double>> tListDouble = TypeReflection(List, [
    TypeInfo.tDouble,
  ]);
  static const TypeReflection<List<int>> tListInt = TypeReflection(List, [
    TypeInfo.tInt,
  ]);
  static const TypeReflection<List<num>> tListNum = TypeReflection(List, [
    TypeInfo.tNum,
  ]);
  static const TypeReflection<List<bool>> tListBool = TypeReflection(List, [
    TypeInfo.tBool,
  ]);

  static const TypeReflection<Map<String, Object>> tMapStringObject =
      TypeReflection(Map, [TypeInfo.tString, TypeInfo.tObject]);
  static const TypeReflection<Map<String, dynamic>> tMapStringDynamic =
      TypeReflection(Map, [TypeInfo.tString, TypeInfo.tDynamic]);
  static const TypeReflection<Map<String, String>> tMapStringString =
      TypeReflection(Map, [TypeInfo.tString, TypeInfo.tString]);
  static const TypeReflection<Map<Object, Object>> tMapObjectObject =
      TypeReflection(Map, [TypeInfo.tObject, TypeInfo.tObject]);

  static const TypeReflection<Set<Object>> tSetObject = TypeReflection(Set, [
    TypeInfo.tObject,
  ]);
  static const TypeReflection<Set<dynamic>> tSetDynamic = TypeReflection(Set, [
    TypeInfo.tDynamic,
  ]);
  static const TypeReflection<Set<String>> tSetString = TypeReflection(Set, [
    TypeInfo.tString,
  ]);
  static const TypeReflection<Set<int>> tSetInt = TypeReflection(Set, [
    TypeInfo.tInt,
  ]);

  static const TypeReflection<Future<Object>> tFutureObject = TypeReflection(
    Future,
    [TypeInfo.tObject],
  );
  static const TypeReflection<Future<dynamic>> tFutureDynamic = TypeReflection(
    Future,
    [TypeInfo.tDynamic],
  );
  static const TypeReflection<Future<String>> tFutureString = TypeReflection(
    Future,
    [TypeInfo.tString],
  );
  static const TypeReflection<Future<bool>> tFutureBool = TypeReflection(
    Future,
    [TypeInfo.tBool],
  );
  static const TypeReflection<Future<int>> tFutureInt = TypeReflection(Future, [
    TypeInfo.tInt,
  ]);
  static final TypeReflection<Future<void>> tFutureVoid = TypeReflection(
    Future,
    [TypeInfo.tVoid],
  );

  static const TypeReflection<FutureOr<Object>> tFutureOrObject =
      TypeReflection(FutureOr, [TypeInfo.tObject]);
  static const TypeReflection<FutureOr<dynamic>> tFutureOrDynamic =
      TypeReflection(FutureOr, [TypeInfo.tDynamic]);
  static const TypeReflection<FutureOr<String>> tFutureOrString =
      TypeReflection(FutureOr, [TypeInfo.tString]);
  static const TypeReflection<FutureOr<bool>> tFutureOrBool = TypeReflection(
    FutureOr,
    [TypeInfo.tBool],
  );
  static const TypeReflection<FutureOr<int>> tFutureOrInt = TypeReflection(
    FutureOr,
    [TypeInfo.tInt],
  );
  static final TypeReflection<FutureOr<void>> tFutureOrVoid = TypeReflection(
    FutureOr,
    [TypeInfo.tVoid],
  );

  static String? getConstantName(
    String typeName, [
    List<String> args = const <String>[],
  ]) {
    switch (typeName) {
      case 'Object':
        return 'tObject';
      case 'dynamic':
        return 'tDynamic';
      case 'String':
        return 'tString';
      case 'double':
        return 'tDouble';
      case 'int':
        return 'tInt';
      case 'num':
        return 'tNum';
      case 'BigInt':
        return 'tBigInt';
      case 'bool':
        return 'tBool';
      case 'void':
        return 'tVoid';
      case 'List':
        {
          if (args.length != 1) {
            return 'tList';
          }
          switch (args[0]) {
            case 'Object':
              return 'tListObject';
            case 'dynamic':
              return 'tListDynamic';
            case 'String':
              return 'tListString';
            case 'double':
              return 'tListDouble';
            case 'int':
              return 'tListInt';
            case 'num':
              return 'tListNum';
            case 'bool':
              return 'tListBool';
            default:
              return null;
          }
        }
      case 'Map':
        {
          if (args.length != 2) {
            return 'tMap';
          }

          var a = '${args[0]};${args[1]}';

          switch (a) {
            case 'Object;Object':
              return 'tMapObjectObject';
            case 'String;String':
              return 'tMapStringString';
            case 'String;dynamic':
              return 'tMapStringDynamic';
            case 'String;Object':
              return 'tMapStringObject';
            default:
              return null;
          }
        }
      case 'Set':
        {
          {
            if (args.length != 1) {
              return 'tSet';
            }
            switch (args[0]) {
              case 'Object':
                return 'tSetObject';
              case 'dynamic':
                return 'tSetDynamic';
              case 'String':
                return 'tSetString';
              case 'int':
                return 'tSetInt';
              default:
                return null;
            }
          }
        }
      case 'Future':
        {
          {
            if (args.length != 1) {
              return 'tFuture';
            }
            switch (args[0]) {
              case 'Object':
                return 'tFutureObject';
              case 'dynamic':
                return 'tFutureDynamic';
              case 'String':
                return 'tFutureString';
              case 'int':
                return 'tFutureInt';
              case 'bool':
                return 'tFutureBool';
              default:
                return null;
            }
          }
        }
      case 'FutureOr':
        {
          {
            if (args.length != 1) {
              return 'tFutureOr';
            }
            switch (args[0]) {
              case 'Object':
                return 'tFutureOrObject';
              case 'dynamic':
                return 'tFutureOrDynamic';
              case 'String':
                return 'tFutureOrString';
              case 'int':
                return 'tFutureOrInt';
              case 'bool':
                return 'tFutureOrBool';
              default:
                return null;
            }
          }
        }
      case 'Function':
        return 'tFunction';
      default:
        return null;
    }
  }

  static List<TypeReflection> toList(
    Iterable<Object> list, {
    bool growable = false,
  }) {
    return list.map((e) => TypeReflection.from(e)).toList(growable: growable);
  }

  /// The Dart [Type].
  final Type type;

  /// Returns the [type] name.
  String get typeName {
    if (hasArguments && type == dynamic) {
      return 'FutureOr';
    }

    var typeStr = type.toString();
    typeStr = TypeInfo.removeTypeGenerics(typeStr);

    return typeStr;
  }

  /// Returns `true` if the parameter [type] is equals to field [type].
  ///
  /// - If [arguments] is provided, also checks [equalsArgumentsTypes].
  bool isOfType(Type type, [List<Type>? arguments]) {
    return typeInfo.isOf(type, arguments);
  }

  final List<TypeReflection>? _argumentsTypeReflection;

  final List<TypeInfo>? _argumentsTypeInfo;

  final List<Object>? _argumentsUnresolved;

  List<Object>? get _argumentsList =>
      _argumentsTypeReflection ?? _argumentsTypeInfo ?? _argumentsUnresolved;

  // Internal [TypeInfo] to avoid unnecessary instantiation.
  final TypeInfo? _typeInfo;

  const TypeReflection(Type type, [List<Object>? arguments])
    : this._(type, arguments, null);

  const TypeReflection._(this.type, [List<Object>? arguments, this._typeInfo])
    : _argumentsTypeReflection = arguments is List<TypeReflection>
          ? arguments
          : null,
      _argumentsTypeInfo = arguments is List<TypeInfo> ? arguments : null,
      _argumentsUnresolved =
          (arguments is! List<TypeReflection> && arguments is! List<TypeInfo>)
          ? arguments
          : null;

  factory TypeReflection.from(Object o) {
    if (o is TypeReflection) {
      return o as TypeReflection<T>;
    } else if (o is Type) {
      return TypeReflection<T>._(o, null, TypeInfo.from(o));
    } else if (o is TypeInfo) {
      return TypeReflection<T>._(o.type, o.arguments, o);
    } else if (o is List<Type>) {
      var t = o[0];
      if (o.length > 1) {
        var args = o.sublist(1).map((e) => TypeInfo.from(e)).toList();
        return TypeReflection<T>._(t, args, TypeInfo<T>.from(t, args));
      } else {
        return TypeReflection<T>._(t, null, TypeInfo<T>.from(t));
      }
    } else {
      throw ArgumentError("Invalid type: $o");
    }
  }

  static final Expando<TypeInfo> _typeReflectionToTypeInfo = Expando(
    'TypeReflection_to_TypeInfo',
  );

  static TypeInfo<T> _toTypeInfo<T>(TypeReflection<T> typeReflection) {
    var typeInfo = _typeReflectionToTypeInfo[typeReflection];
    if (typeInfo == null) {
      typeInfo = TypeInfo<T>.fromType(
        typeReflection.type,
        typeReflection.argumentsAsTypeInfo,
      );
      _typeReflectionToTypeInfo[typeReflection] = typeInfo;
    }
    return typeInfo as TypeInfo<T>;
  }

  /// Returns a [TypeInfo] of this instance.
  TypeInfo get typeInfo => _typeInfo ?? _toTypeInfo<T>(this);

  /// Returns the [arguments] length.
  int get argumentsLength {
    var arguments = _argumentsList;
    return arguments != null ? arguments.length : 0;
  }

  /// Returns the arguments of this type.
  /// Example: `Map<String, int>` will return `[String, int]`.
  List<TypeReflection> get arguments {
    var argumentsTypeReflection = _argumentsTypeReflection;
    if (argumentsTypeReflection != null) {
      return UnmodifiableListView<TypeReflection>(argumentsTypeReflection);
    }

    var argumentsTypeInfo = _argumentsTypeInfo;
    if (argumentsTypeInfo != null) {
      var args = argumentsTypeInfo
          .map((e) => e.asTypeReflection)
          .toList(growable: false);
      return UnmodifiableListView<TypeReflection>(args);
    }

    var argumentsUnresolved = _argumentsUnresolved;
    if (argumentsUnresolved != null) {
      var args = argumentsUnresolved
          .map((e) => TypeReflection.from(e))
          .toList(growable: false);
      return UnmodifiableListView<TypeReflection>(args);
    }

    return UnmodifiableListView(<TypeReflection>[]);
  }

  /// Returns the [arguments] of this type as [TypeInfo].
  List<TypeInfo> get argumentsAsTypeInfo {
    var argumentsTypeInfo = _argumentsTypeInfo;
    if (argumentsTypeInfo != null) {
      return UnmodifiableListView<TypeInfo>(argumentsTypeInfo);
    }

    var argumentsTypeReflection = _argumentsTypeReflection;
    if (argumentsTypeReflection != null) {
      var args = argumentsTypeReflection
          .map((e) => e.typeInfo)
          .toList(growable: false);
      return UnmodifiableListView<TypeInfo>(args);
    }

    var argumentsUnresolved = _argumentsUnresolved;
    if (argumentsUnresolved != null) {
      var args = argumentsUnresolved
          .map((e) => TypeInfo.from(e))
          .toList(growable: false);
      return UnmodifiableListView<TypeInfo>(args);
    }

    return UnmodifiableListView(<TypeInfo>[]);
  }

  /// Returns `true` if this type has [arguments].
  bool get hasArguments {
    var arguments = _argumentsList;
    return arguments != null && arguments.isNotEmpty;
  }

  /// Returns `true` if [arguments] have equals [types].
  bool equalsArgumentsTypes(List<Type> types) {
    if (!hasArguments) {
      return types.isEmpty;
    }

    return typeInfo.equalsArgumentsTypes(types);
  }

  /// Returns `true` if [type] is `String`, `int`, `double`, `num` or `bool`.
  bool get isPrimitiveType => typeInfo.isPrimitiveType;

  /// Returns `true` if [type] is a collection ([List], [Iterable], [Map] or [Set]).
  bool get isCollectionType => typeInfo.isCollection;

  /// Returns `true` if [type] is `Map`.
  bool get isMapType => typeInfo.isMap;

  /// Returns `true` if [type] is `Iterable`.
  bool get isIterableType => typeInfo.isIterable;

  /// Returns `true` if [type] is `int`.
  bool get isIntType => type == int;

  /// Returns `true` if [type] is `double`.
  bool get isDoubleType => type == double;

  /// Returns `true` if [type] is `num`.
  bool get isNumType => type == num;

  /// Returns `true` if [type] is [BigInt].
  bool get isBigInt => type == BigInt;

  /// Returns `true` if [type] is `int`, `double` or `num`.
  bool get isNumberType => isIntType || isDoubleType || isNumType;

  /// Returns `true` if [type] is `int`, `double`, `num` or [BigInt].
  /// See [isNumberType] and [isBigInt]
  bool get isNumericType => isNumberType || isBigInt;

  /// Returns `true` if [type] is `bool`.
  bool get isBoolType => type == bool;

  /// Returns `true` if [type] is `String`.
  bool get isStringType => type == String;

  /// Returns `true` if [type] is `Object`.
  bool get isObjectType => type == Object;

  /// Returns `true` if [type] is `dynamic`.
  bool get isDynamicType => type == dynamic;

  /// Returns `true` if [type] is `Object` or `dynamic`.
  bool get isObjectOrDynamicType => isObjectType || isDynamicType;

  /// Returns `true` if [type] is a [List].
  bool get isListType => typeInfo.isList;

  /// Returns `true` if [type] is a [Set].
  bool get isSetType => typeInfo.isSet;

  /// Returns `true` if [type] [isPrimitiveType] or [isCollection].
  bool get isBasicType => isPrimitiveType || isCollectionType;

  /// Returns `true` if [type] can be an entity (![isObjectOrDynamicType] && ![isBasicType]).
  bool get isEntityType => !isObjectOrDynamicType && !isBasicType;

  /// Returns `true` if [type] is a [List] of entities.
  bool get isListEntity =>
      isListType && hasArguments && arguments.first.isEntityType;

  /// Returns `true` if [type] [isIterableType] of entities.
  bool get isIterableEntity =>
      isIterableType && hasArguments && arguments.first.isEntityType;

  /// The [TypeReflection] of the [List] elements type.
  TypeReflection? get listEntityType =>
      isIterableEntity ? arguments.first : null;

  /// The [TypeReflection] of the [List] elements type.
  TypeReflection? get listType => isIterableType ? arguments.firstOrNull : null;

  /// The [TypeReflection] of the [Map] key type.
  TypeReflection? get mapKeyType => isMapType ? arguments.firstOrNull : null;

  /// The [TypeReflection] of the [Map] value type.
  TypeReflection? get mapValueType {
    if (isMapType) {
      var args = arguments;
      return args.length > 1 ? args[1] : null;
    } else {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TypeReflection && typeInfo == other.typeInfo;

  @override
  int get hashCode =>
      type.hashCode ^ _listEqualityTypeReflection.hash(arguments);

  @override
  String toString() {
    return hasArguments ? '$typeName<${arguments.join(',')}>' : typeName;
  }
}

typedef FieldGetter<T> = T Function();
typedef FieldSetter<T> = void Function(T v);

/// Resolves a [field] (or parameter) name to a key of [map], or `null` when
/// [map] has none for it.
///
/// The key must depend only on [field] and the keys of [map] (their order
/// included), not on its values: [ClassReflection.createInstanceFromMap]
/// reuses a resolution for maps with the same keys, in the same order, while
/// the same resolver (`identical`) is used.
typedef FieldNameResolver = String? Function(
  String field,
  Map<String, Object?> map,
);

typedef FieldValueResolver = Object? Function(
  String field,
  Object? value,
  TypeReflection type,
);

/// A class field reflection.
abstract class BasicFieldReflection<O, T> extends ElementReflection<O>
    implements ParameterReflection {
  /// Returns [Type] of this field.
  @override
  final TypeReflection type;

  /// Returns name of this field.
  @override
  final String name;

  /// Returns `true` if this field is nullable.
  @override
  final bool nullable;

  /// Returns `true` if this field is NOT [nullable].
  @override
  bool get required => !nullable;

  /// The default value of the field.
  ///
  /// ** Not implemented for fields: always `null`.
  @override
  Object? get defaultValue => null;

  /// Returns `true` if [defaultValue] is NOT `null`.
  ///
  /// ** Not implemented for fields: always `false`.
  @override
  bool get hasDefaultValue => false;

  /// Returns `true` if this field is final.
  final bool isFinal;

  @override
  final List<Object> _annotations;

  /// The field annotations.
  @override
  List<Object> get annotations => _annotations;

  /// Returns the [JsonField] of this field.
  List<JsonField> get jsonFieldAnnotations =>
      _annotations.whereType<JsonField>().toList();

  /// Returns the [JsonAnnotation] of this field.
  ///
  /// See [JsonField] and [JsonFieldAlias].
  @override
  List<JsonAnnotation> get jsonAnnotations =>
      _annotations.whereType<JsonAnnotation>().toList();

  /// Returns the [JsonFieldAlias] of this field.
  @override
  List<JsonFieldAlias> get jsonFieldAliasAnnotations =>
      jsonAnnotations.whereType<JsonFieldAlias>().toList();

  BasicFieldReflection(
    super.classReflection,
    super.declaringType,
    this.type,
    this.name,
    this.nullable,
    this.isFinal,
    List<Object>? annotations,
  ) : _annotations = annotations == null || annotations.isEmpty
          ? _annotationsEmpty
          : UnmodifiableListView<Object>(annotations);

  bool? _hasJsonFieldHidden;

  bool get hasJsonFieldHidden =>
      _hasJsonFieldHidden ??= jsonFieldAnnotations.hasHidden;

  bool? _hasJsonFieldVisible;

  bool get hasJsonFieldVisible =>
      _hasJsonFieldVisible ??= jsonFieldAnnotations.hasVisible;

  String? _jsonName;

  @override
  String get jsonName => _jsonName ??= jsonFieldAliasAnnotations.alias ?? name;

  bool? _hasJsonNameAlias;

  @override
  bool get hasJsonNameAlias =>
      _hasJsonNameAlias ??= jsonFieldAliasAnnotations.alias != null;

  @override
  String resolveName(bool jsonName) => jsonName ? this.jsonName : name;

  /// Returns this field value.
  T get();

  bool get hasSetter;

  /// Sets this field value.
  /// See [setNullable].
  void set(T v);

  /// Sets this field value, allowing a nullable value.
  /// Throws an [ArgumentError] if [v] can't be `null`.
  /// See [set].
  void setNullable(T? v);

  /// Returns `true` if this [Field] can be an entity field.
  /// Usually an entity field can be used in a `JSON`, `toJson` and `fromJson`.
  bool get isEntityField {
    var ok = hasSetter || isFinal || type.isCollectionType;

    if (ok) {
      return !isJsonFieldHidden;
    } else {
      return isJsonFieldVisible;
    }
  }

  /// Returns `true` if this field has a [JsonField] annotation with [JsonField.isVisible].
  bool get isJsonFieldVisible {
    for (var a in jsonFieldAnnotations) {
      if (a.isVisible) {
        return true;
      }
    }
    return false;
  }

  /// Returns `true` if this field has a [JsonField] annotation with [JsonField.isHidden].
  bool get isJsonFieldHidden {
    for (var a in jsonFieldAnnotations) {
      if (a.isHidden) {
        return true;
      }
    }
    return false;
  }

  @override
  String toString();
}

typedef FieldReflectionGetterAccessor<O, T> = FieldGetter<T> Function(O? obj);
typedef FieldReflectionSetterAccessor<O, T> = FieldSetter<T> Function(O? obj);

/// Returns the field's value of [obj]: `(o) => o.name`. See
/// [FieldReflection.direct].
typedef FieldDirectGetter<O, T> = T Function(O obj);

/// Sets the field's [value] of [obj]: `(o, v) => o.name = v`. See
/// [FieldReflection.direct].
typedef FieldDirectSetter<O, T> = void Function(O obj, T value);

/// A class field reflection.
class FieldReflection<O, T> extends BasicFieldReflection<O, T> {
  /// A [Function] that returns the field getter.
  final FieldReflectionGetterAccessor<O, T> getterAccessor;

  /// A [Function] that returns the field setter.
  final FieldReflectionSetterAccessor<O, T>? setterAccessor;

  /// Returns the associated object ([O]) of this field.
  /// Returns `null` for static fields.
  final O? object;

  /// For a [FieldReflection.direct]: the getter, called directly by [get]
  /// and [getFor]. `null` for a field built with accessors (code generated
  /// before `2.15.0`).
  final FieldDirectGetter<O, T>? _directGetter;

  /// For a [FieldReflection.direct] with a setter: the setter, called
  /// directly by [set] and [setFor].
  final FieldDirectSetter<O, T>? _directSetter;

  @override
  bool get isStatic => false;

  FieldReflection(
    super.classReflection,
    super.declaringType,
    super.type,
    super.name,
    super.nullable,
    this.getterAccessor,
    this.setterAccessor,
    this.object,
    super.isFinal, [
    super.annotations,
  ]) : _directGetter = null,
       _directSetter = null;

  /// A field read and written by a [getter] and a [setter] (`null` for a
  /// field without a setter) that take the object: `(o) => o.name` and
  /// `(o, v) => o.name = v`. The generated code since `2.15.0`.
  ///
  /// Before, each field had a getter and a setter accessor ([getterAccessor],
  /// [setterAccessor]: four closures, each capturing the object), which were
  /// most of the compiled size of a field's reflection. These two are typed
  /// and capture nothing, and [get]/[getFor]/[set]/[setFor] call them
  /// directly. (A `switch` per class instead, by field index, was smaller
  /// still, but its result needed a cast to [T] per read: ~3x slower
  /// [get].) [getterAccessor] and [setterAccessor] (public API) are built on
  /// them.
  FieldReflection.direct(
    super.classReflection,
    super.declaringType,
    super.type,
    super.name,
    super.nullable,
    FieldDirectGetter<O, T> getter,
    FieldDirectSetter<O, T>? setter,
    this.object,
    super.isFinal, [
    super.annotations,
  ]) : _directGetter = getter,
       _directSetter = setter,
       getterAccessor = ((o) =>
           () => getter(o as O)),
       // Parenthesized: a trailing `=>` would be the constructor's body.
       setterAccessor = setter == null
           ? null
           : ((o) =>
                 (v) => setter(o as O, v));

  FieldReflection._(
    super.classReflection,
    super.declaringType,
    super.type,
    super.name,
    super.nullable,
    this.getterAccessor,
    this.setterAccessor,
    this.object,
    super.isFinal,
    super._annotations,
    this._directGetter,
    this._directSetter,
  );

  /// Returns a new instance that references [object].
  FieldReflection<O, T> withObject(O object) {
    return FieldReflection<O, T>._(
        classReflection,
        declaringType,
        type,
        name,
        nullable,
        getterAccessor,
        setterAccessor,
        object,
        isFinal,
        _annotations,
        _directGetter,
        _directSetter,
      )
      .._hasJsonFieldHidden = _hasJsonFieldHidden
      .._hasJsonFieldVisible = _hasJsonFieldVisible
      .._hasJsonNameAlias = _hasJsonNameAlias
      .._jsonName = _jsonName;
  }

  FieldGetter<T>? _getter;

  @override
  T get() {
    final directGetter = _directGetter;
    if (directGetter != null) {
      return directGetter(object as O);
    }
    final getter = _getter ??= getterAccessor(object);
    return getter();
  }

  /// Returns this field value for the [object] instance.
  T getFor(O object) {
    final directGetter = _directGetter;
    if (directGetter != null) {
      return directGetter(object);
    }
    final getter = getterAccessor(object);
    return getter();
  }

  FieldSetter<T>? _setter;

  @override
  bool get hasSetter => _setter != null || setterAccessor != null;

  FieldReflectionSetterAccessor<O, T> _resolveSetterAccessor() {
    final setterAccessor = this.setterAccessor;
    if (setterAccessor == null) {
      if (isFinal) {
        throw StateError('Final field: $className.$name');
      } else {
        throw StateError('Field without setter: $className.$name');
      }
    }
    return setterAccessor;
  }

  FieldSetter<T> _resolveSetter() =>
      _setter ??= _resolveSetterAccessor()(object);

  @override
  void set(T v) {
    final directSetter = _directSetter;
    if (directSetter != null) {
      directSetter(object as O, v);
      return;
    }
    // Also a `FieldReflection.direct` without setter: throws.
    final setter = _resolveSetter();
    setter(v);
  }

  /// Sets this field value for the [object] instance.
  /// See [setNullable].
  void setFor(O object, T v) {
    final directSetter = _directSetter;
    if (directSetter != null) {
      directSetter(object, v);
      return;
    }
    final setterAccessor = _resolveSetterAccessor();
    final setter = setterAccessor(object);
    setter(v);
  }

  @override
  void setNullable(T? v) {
    final setter = _resolveSetter();
    _callSetterNullable(setter, v);
  }

  /// Sets this field value, allowing a nullable value.
  /// Throws an [ArgumentError] if [v] can't be `null`.
  /// See [set].
  void setNullableFor(O object, T? v) {
    final setterAccessor = _resolveSetterAccessor();
    final setter = setterAccessor(object);
    _callSetterNullable(setter, v);
  }

  void _callSetterNullable(FieldSetter<T> setter, T? v) {
    if (v == null) {
      T vNull;
      try {
        vNull = null as T;
      } catch (e) {
        throw ArgumentError(
          "Field can't be set to `null`: $className.$name ($T)",
        );
      }
      setter(vNull);
    } else {
      setter(v);
    }
  }

  @override
  String toString() {
    return 'FieldReflection{ class: $className, name: $name, type: ${nullable ? '$type?' : '$type'}, static: $isStatic, final: $isFinal }${object != null ? '<$object>' : ''}';
  }
}

typedef StaticFieldReflectionGetterAccessor<T> = FieldGetter<T> Function();
typedef StaticFieldReflectionSetterAccessor<T> = FieldSetter<T> Function();

/// A class static-field reflection.
/// Extends [FieldReflection].
class StaticFieldReflection<O, T> extends BasicFieldReflection<O, T> {
  /// A [Function] that returns the field getter.
  final StaticFieldReflectionGetterAccessor<T> getterAccessor;

  /// A [Function] that returns the field setter.
  final StaticFieldReflectionSetterAccessor<T>? setterAccessor;

  @override
  bool get isStatic => true;

  StaticFieldReflection(
    super.classReflection,
    super.declaringType,
    super.type,
    super.name,
    super.nullable,
    this.getterAccessor,
    this.setterAccessor,
    super.isFinal, [
    super.annotations,
  ]);

  FieldGetter<T>? _getter;

  @override
  T get() {
    final getter = _getter ??= getterAccessor();
    return getter();
  }

  FieldSetter<T>? _setter;

  @override
  bool get hasSetter => _setter != null || setterAccessor != null;

  StaticFieldReflectionSetterAccessor<T> _resolveSetterAccessor() {
    final setterAccessor = this.setterAccessor;
    if (setterAccessor == null) {
      if (isFinal) {
        throw StateError('Final field: $className.$name');
      } else {
        throw StateError('Field without setter: $className.$name');
      }
    }
    return setterAccessor;
  }

  FieldSetter<T> _resolveSetter() => _setter ??= _resolveSetterAccessor()();

  @override
  void set(T v) {
    final setter = _resolveSetter();
    setter(v);
  }

  @override
  void setNullable(T? v) {
    final setter = _resolveSetter();
    _callSetterNullable(setter, v);
  }

  void _callSetterNullable(FieldSetter<T> setter, T? v) {
    if (v == null) {
      T vNull;
      try {
        vNull = null as T;
      } catch (e) {
        throw ArgumentError(
          "Field can't be set to `null`: $className.$name ($T)",
        );
      }
      setter(vNull);
    } else {
      setter(v);
    }
  }

  @override
  String toString() {
    return 'StaticFieldReflection{ class: $className, name: $name, type: ${nullable ? '$type?' : '$type'}, static: $isStatic, final: $isFinal }';
  }
}

const Object absentParameterValue = _AbsentParameterValue();
const Object absentParameterValueRequired = _AbsentParameterValue(
  required: true,
);

const Object unresolvedParameterValue = _UnresolvedParameterValue();
const Object unresolvedParameterValueRequired = _UnresolvedParameterValue(
  required: true,
);

abstract class _ParameterValue {
  final bool required;
  final int _hashCode;

  // An initializing formal would rename the parameter to `_hashCode`, which
  // reads as the field it backs rather than as the value being supplied.
  const _ParameterValue({this.required = false, required int hashCode})
    // ignore: prefer_initializing_formals
    : _hashCode = hashCode;

  String get type;

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => _hashCode;

  @override
  String toString() => required ? '<$type>[required]' : '<$type>';
}

class _AbsentParameterValue extends _ParameterValue {
  const _AbsentParameterValue({super.required})
    : super(hashCode: required ? 1 : 2);

  @override
  String get type => 'absent_parameter';
}

extension _ParameterReflectionOmittable on ParameterReflection {
  /// Whether a call can omit this parameter when its value is absent or
  /// `null`, so it takes its default value (`null` without one): it isn't
  /// [required], and it's [nullable] or has a default value.
  bool get isOmittable => !required && (nullable || hasDefaultValue);
}

/// See [ConstructorReflection.absentArgument].
class _AbsentArgument {
  const _AbsentArgument();

  @override
  String toString() => 'absentArgument';
}

class _UnresolvedParameterValue extends _ParameterValue {
  const _UnresolvedParameterValue({super.required})
    : super(hashCode: required ? 11 : 12);

  @override
  String get type => 'unresolved_parameter';
}

typedef ParameterProvider = Object? Function(
  ParameterReflection parameter,
  int? parameterIndex,
);

typedef _ParameterValueEntry = MapEntry<String, Object?>;

/// Helper for [ParameterReflection] value resolver,
/// used by [FunctionReflection.methodInvocation].
class _ParameterResolver {
  final ParameterProvider parameterProvider;
  final int normalParametersLength;
  final int optionalParametersLength;

  final int offsetOptional;
  final int offsetNamed;

  _ParameterResolver(
    this.parameterProvider,
    this.normalParametersLength,
    this.optionalParametersLength,
  ) : offsetOptional = normalParametersLength,
      offsetNamed = normalParametersLength + optionalParametersLength;

  List<_ParameterValueEntry> resolveNormal(
    List<ParameterReflection> parameters,
  ) => parameters.mapIndexed(_resolveNormal).toList();

  List<_ParameterValueEntry> resolveOptional(
    List<ParameterReflection> parameters,
  ) => parameters.mapIndexed(_resolveOptional).toList();

  Map<String, dynamic> resolveNamed(
    Map<String, ParameterReflection> parameters,
  ) => Map<String, dynamic>.fromEntries(
    parameters.values.mapIndexed(_resolveNamed),
  );

  _ParameterValueEntry _resolveNormal(int i, ParameterReflection p) {
    try {
      return _ParameterValueEntry(p.name, parameterProvider(p, i));
    } on TypeError {
      return _ParameterValueEntry(p.name, unresolvedParameterValue);
    }
  }

  _ParameterValueEntry _resolveOptional(int i, ParameterReflection p) {
    try {
      return _ParameterValueEntry(
        p.name,
        parameterProvider(p, offsetOptional + i),
      );
    } on TypeError {
      return _ParameterValueEntry(p.name, unresolvedParameterValue);
    }
  }

  _ParameterValueEntry _resolveNamed(int i, ParameterReflection p) {
    try {
      return _ParameterValueEntry(
        p.name,
        parameterProvider(p, offsetNamed + i),
      );
    } on TypeError {
      return _ParameterValueEntry(p.name, unresolvedParameterValue);
    }
  }
}

/// Base class for methods.
abstract class FunctionReflection<O, R> extends ElementReflection<O>
    implements Comparable<FunctionReflection> {
  /// The name of this method.
  final String name;

  /// The return [Type] of this method. Returns `null` for void type.
  final TypeReflection? returnType;

  /// `true` if the returned value of this method can be `null`.
  final bool returnNullable;

  /// The normal parameters [Type]s of this method.
  final List<ParameterReflection> normalParameters;

  /// The optional parameters [Type]s of this method.
  final List<ParameterReflection> optionalParameters;

  /// The named parameters [Type]s of this method.
  final Map<String, ParameterReflection> namedParameters;

  List<String>? _positionalParametersNames;

  /// The names of the positional parameters ([normalParameters] + [optionalParameters]).
  List<String> get positionalParametersNames =>
      _positionalParametersNames ??= UnmodifiableListView<String>([
        ...normalParameters.map((p) => p.name),
        ...optionalParameters.map((p) => p.name),
      ]);

  List<ParameterReflection>? _allParameters;

  /// Returns all the parameters: [normalParameters], [optionalParameters], [namedParameters].
  List<ParameterReflection> get allParameters =>
      _allParameters ??= UnmodifiableListView<ParameterReflection>([
        ...normalParameters,
        ...optionalParameters,
        ...namedParameters.values,
      ]);

  List<String>? _allParametersNames;

  /// Returns [allParameters] names.
  List<String> get allParametersNames => _allParametersNames ??=
      List<String>.unmodifiable(allParameters.map((e) => e.name));

  List<String>? _allJsonParametersNames;

  /// Returns [allParameters] names.
  List<String> get allJsonParametersNames => _allJsonParametersNames ??=
      List<String>.unmodifiable(allParameters.map((e) => e.jsonName));

  List<String> resolveAllParametersNames(bool jsonName) =>
      jsonName ? allJsonParametersNames : allParametersNames;

  bool? _hasJsonNameAlias;

  /// Returns `true` if any field or constructor parameter uses a [JsonFieldAlias].
  bool get hasJsonNameAlias =>
      _hasJsonNameAlias ??= allParameters.any((p) => p.hasJsonNameAlias);

  /// The method annotations.
  List<Object> annotations;

  /// The Dart function for the method or constructor.
  Function get _function;

  FunctionReflection(
    super.classReflection,
    super.declaringType,
    this.name,
    this.returnType,
    this.returnNullable,
    List<ParameterReflection>? normalParameters,
    List<ParameterReflection>? optionalParameters,
    Map<String, ParameterReflection>? namedParameters,
    List<Object>? annotations,
  ) : normalParameters = normalParameters == null || normalParameters.isEmpty
          ? _parametersEmpty
          : UnmodifiableListView<ParameterReflection>(normalParameters),
      optionalParameters =
          optionalParameters == null || optionalParameters.isEmpty
          ? _parametersEmpty
          : UnmodifiableListView<ParameterReflection>(optionalParameters),
      namedParameters = namedParameters == null || namedParameters.isEmpty
          ? _namedParametersEmpty
          : Map<String, ParameterReflection>.unmodifiable(namedParameters),
      annotations = annotations == null || annotations.isEmpty
          ? _annotationsEmpty
          : UnmodifiableListView<Object>(annotations);

  FunctionReflection._(
    super.classReflection,
    super.declaringType,
    this.name,
    this.returnType,
    this.returnNullable,
    this.normalParameters,
    this.optionalParameters,
    this.namedParameters,
    this.annotations,
  );

  /// Returns the amount of parameters.
  int get parametersLength =>
      normalParameters.length +
      optionalParameters.length +
      namedParameters.length;

  /// Returns the amount of positional parameters ([normalParameters] + [optionalParameters]).
  int get positionalParametersLength =>
      normalParameters.length + optionalParameters.length;

  /// Returns `true` if this methods has no arguments/parameters.
  bool get hasNoParameters =>
      normalParameters.isEmpty &&
      optionalParameters.isEmpty &&
      namedParameters.isEmpty;

  /// Returns the amount of required parameters.
  int get requiredParametersLength =>
      normalParameters.length +
      namedParameters.values.where((p) => p.required).length;

  List<TypeReflection>? _normalParametersTypeReflection;

  /// Returns the [normalParameters] [TypeReflection]s.
  List<TypeReflection> get normalParametersTypeReflection =>
      _normalParametersTypeReflection ??= List<TypeReflection>.unmodifiable(
        normalParameters.map((e) => e.type),
      );

  List<Type>? _normalParametersTypes;

  /// Returns the [normalParameters] [Type]s.
  List<Type> get normalParametersTypes => _normalParametersTypes ??=
      List<Type>.unmodifiable(normalParameters.map((e) => e.type.type));

  List<String>? _normalParametersNames;

  /// Returns the [normalParameters] names.
  List<String> get normalParametersNames => _normalParametersNames ??=
      List<String>.unmodifiable(normalParameters.map((e) => e.name));

  List<TypeReflection>? _optionalParametersTypeReflection;

  /// Returns the [optionalParameters] [TypeReflection]s.
  List<TypeReflection> get optionalParametersTypeReflection =>
      _optionalParametersTypeReflection ??= List<TypeReflection>.unmodifiable(
        optionalParameters.map((e) => e.type),
      );

  List<Type>? _optionalParametersTypes;

  /// Returns the [optionalParameters] [Type]s.
  List<Type> get optionalParametersTypes => _optionalParametersTypes ??=
      List<Type>.unmodifiable(optionalParameters.map((e) => e.type.type));

  List<String>? _optionalParametersNames;

  /// Returns the [optionalParameters] names.
  List<String> get optionalParametersNames => _optionalParametersNames ??=
      List<String>.unmodifiable(optionalParameters.map((e) => e.name));

  /// Returns the [namedParameters] [TypeReflection]s.
  Map<String, TypeReflection> get namedParametersTypeReflection =>
      namedParameters.map((k, v) => MapEntry(k, v.type));

  /// Returns the [namedParameters] [Type]s.
  Map<String, Type> get namedParametersTypes =>
      namedParameters.map((k, v) => MapEntry(k, v.type.type));

  List<String>? _namedParametersNames;

  /// Returns the [namedParameters] names.
  List<String> get namedParametersNames =>
      _namedParametersNames ??= List<String>.unmodifiable(namedParameters.keys);

  /// Returns a [List] of [ParameterReflection] that matches [test].
  Iterable<ParameterReflection> parametersWhere(
    bool Function(ParameterReflection parameter) test,
  ) => allParameters.where(test);

  /// Returns a [List] of parameters names that matches [test].
  Iterable<String> parametersNamesWhere(
    bool Function(ParameterReflection parameter) test, {
    bool jsonName = false,
    String Function(ParameterReflection parameter, String name)? nameResolver,
  }) => allParameters.where(test).map((e) {
    var name = e.resolveName(jsonName);
    if (nameResolver != null) {
      name = nameResolver(e, name);
    }
    return name;
  });

  /// Returns a [ParameterReflection] by [name].
  ParameterReflection? getParameterByName(
    String name, {
    bool jsonName = false,
  }) {
    for (var p in normalParameters) {
      if (p.resolveName(jsonName) == name) return p;
    }

    for (var p in optionalParameters) {
      if (p.resolveName(jsonName) == name) return p;
    }

    for (var p in namedParameters.values) {
      if (p.resolveName(jsonName) == name) return p;
    }

    return null;
  }

  /// Returns [allParameters] in [names] list.
  List<ParameterReflection> getParametersByNames(
    Iterable<String> names, {
    bool jsonName = false,
  }) => allParameters
      .where((p) => names.contains(p.resolveName(jsonName)))
      .toList();

  /// Returns a [ParameterReflection] by [index].
  ///
  /// Indexes follow [allParameters]: [normalParameters], then
  /// [optionalParameters], then [namedParameters].
  ParameterReflection? getParameterByIndex(int index) {
    if (index < normalParameters.length) {
      return normalParameters[index];
    }

    var offsetOptional = normalParameters.length;

    if (index < offsetOptional + optionalParameters.length) {
      return optionalParameters[index - offsetOptional];
    }

    // Named parameters start after the positional ones, so the offset here
    // has to include `optionalParameters` too.
    var offsetNamed = positionalParametersLength;

    if (index < offsetNamed + namedParameters.length) {
      return namedParameters.values.elementAt(index - offsetNamed);
    }

    return null;
  }

  /// Returns `true` if [parameters] is equals to [normalParameters].
  bool equalsNormalParametersTypes(
    List<Type> parameters, {
    bool equivalency = false,
  }) => equivalency
      ? TypeInfo.equivalentTypeList(normalParametersTypes, parameters)
      : TypeInfo.equalsTypeList(normalParametersTypes, parameters);

  /// Returns `true` if [parameters] is equals to [optionalParameters].
  bool equalsOptionalParametersTypes(
    List<Type> parameters, {
    bool equivalency = false,
  }) => equivalency
      ? TypeInfo.equivalentTypeList(optionalParametersTypes, parameters)
      : TypeInfo.equalsTypeList(optionalParametersTypes, parameters);

  /// Returns `true` if [parameters] is equals to [namedParameters].
  bool equalsNamedParametersTypes(
    Map<String, Type> parameters, {
    bool equivalency = false,
  }) => equivalency
      ? _mapEquivalencyType.equals(namedParametersTypes, parameters)
      : _mapEqualityType.equals(namedParametersTypes, parameters);

  /// Creates a [MethodInvocation] using [map] entries as parameters.
  MethodInvocation<O> methodInvocationFromMap(
    Map<String, dynamic> map, {
    FieldValueResolver? reviver,
    FieldNameResolver? nameResolver,
    bool jsonName = false,
  }) {
    if (jsonName) {
      final fieldsAliases = classReflection.fieldsJsonNameAliases;
      final fieldsAliasesReverse = classReflection.fieldsJsonNameAliasesReverse;

      return methodInvocation(
        (p, i) => _parameterResolverJsonAlias(
          p,
          i,
          map,
          nameResolver,
          reviver,
          fieldsAliases,
          fieldsAliasesReverse,
        ),
      );
    } else {
      return methodInvocation(
        (p, i) => _parameterResolver(p, i, map, nameResolver, reviver),
      );
    }
  }

  Object? _parameterResolverJsonAlias(
    ParameterReflection p,
    int? i,
    Map<String, dynamic> map,
    FieldNameResolver? nameResolver,
    FieldValueResolver? reviver,
    Map<String, String> fieldsAliases,
    Map<String, String> fieldsAliasesReverse,
  ) {
    String? pJsonName = p.jsonName;
    String? pName = p.name;

    final inMap = nameResolver != null
        ? (String? n) {
            if (n == null) return null;
            n = nameResolver(n, map) ?? n;
            return map.containsKey(n) ? n : null;
          }
        : (String? n) {
            if (n == null) return null;
            return map.containsKey(n) ? n : null;
          };

    String? pJsonName2;
    String? pName2;

    var contains = false;
    String? name;
    Object? val;

    if ((pJsonName2 = inMap(pJsonName)) != null) {
      name = pJsonName;
      val = map[pJsonName2];
      contains = true;
    } else if ((pName2 = inMap(pName)) != null) {
      name = pName;
      val = map[pName2];
      contains = true;
    } else {
      var fAlias1 = fieldsAliases[pName];
      var fAlias2 = fieldsAliasesReverse[pName];

      if ((fAlias1 = inMap(fAlias1)) != null) {
        name = p.name;
        val = map[fAlias1];
        contains = true;
      } else if ((fAlias2 = inMap(fAlias2)) != null) {
        name = p.name;
        val = map[fAlias2];
        contains = true;
      }
    }

    return _resolveValue(p, name ?? p.name, val, contains, reviver);
  }

  Object? _parameterResolver(
    ParameterReflection p,
    int? i,
    Map<String, dynamic> map,
    FieldNameResolver? nameResolver,
    FieldValueResolver? reviver,
  ) {
    var pName = p.name;

    if (nameResolver != null) {
      pName = nameResolver(pName, map) ?? pName;
    }

    var contains = false;
    Object? val;

    if (map.containsKey(pName)) {
      val = map[pName];
      contains = true;
    }

    return _resolveValue(p, p.name, val, contains, reviver);
  }

  // Resolve the value, reviving it if needed:
  Object? _resolveValue(
    ParameterReflection p,
    String pName,
    Object? val,
    bool contains,
    FieldValueResolver? reviver,
  ) {
    if (reviver != null) {
      var type = p.type;
      var valRevived = reviver(pName, val, type);
      if (valRevived != null) {
        if (valRevived is List &&
            type.isListEntity &&
            valRevived.any((e) => e == null)) {
          var valRevivedUnresolved = valRevived
              .map((e) => e ?? unresolvedParameterValue)
              .toList();
          return valRevivedUnresolved;
        }
        return valRevived;
      }

      if (contains) {
        if (val == null) {
          return null;
        } else {
          return p.required
              ? unresolvedParameterValueRequired
              : unresolvedParameterValue;
        }
      } else {
        return p.required ? absentParameterValueRequired : absentParameterValue;
      }
    } else {
      if (val != null) return val;

      if (contains) {
        return null;
      } else {
        return p.required ? absentParameterValueRequired : absentParameterValue;
      }
    }
  }

  /// Creates a [MethodInvocation] using [parameterProvider].
  MethodInvocation<O> methodInvocation(ParameterProvider parameterProvider) {
    final normalParameters = this.normalParameters;
    final optionalParameters = this.optionalParameters;
    final namedParameters = this.namedParameters;

    var parameterResolver = _ParameterResolver(
      parameterProvider,
      normalParameters.length,
      optionalParameters.length,
    );

    var normalValues = parameterResolver.resolveNormal(normalParameters);
    var optionalValues = parameterResolver.resolveOptional(optionalParameters);
    var namedValues = parameterResolver.resolveNamed(namedParameters);

    // If has some unresolved parameter tries to resolve it again.
    // This will allow use of the current cached entities in
    // a `JsonEntityCache` (if in use).
    var normalValuesHasUnresolved = _hasUnresolvedParameterValue(normalValues);
    var optionalValuesHasUnresolved = _hasUnresolvedParameterValue(
      optionalValues,
    );
    var namedValuesHasUnresolved = _hasUnresolvedParameterValue(
      namedValues.entries,
    );

    if (normalValuesHasUnresolved ||
        optionalValuesHasUnresolved ||
        namedValuesHasUnresolved) {
      if (normalValuesHasUnresolved) {
        normalValues = parameterResolver.resolveNormal(normalParameters);
      }

      if (optionalValuesHasUnresolved) {
        optionalValues = parameterResolver.resolveOptional(optionalParameters);
      }

      if (namedValuesHasUnresolved) {
        namedValues = parameterResolver.resolveNamed(namedParameters);
      }

      if (_hasUnresolvedParameterValueRequired(normalValues) ||
          _hasUnresolvedParameterValueRequired(optionalValues) ||
          _hasUnresolvedParameterValueRequired(namedValues.entries)) {
        throw UnresolvedParameterError(
          this,
          normalValues,
          optionalValues,
          namedValues,
        );
      }
    }

    while (optionalValues.isNotEmpty) {
      var lastIndex = optionalValues.length - 1;

      var entry = optionalValues[lastIndex];
      var value = entry.value;
      var isAbsent =
          value.isAbsentParameterValue || value.isUnresolvedParameterValue;
      if (value != null && !isAbsent) break;

      var lastParam = this.optionalParameters[lastIndex];

      if (isAbsent) {
        optionalValues.removeAt(lastIndex);
      } else {
        if (lastParam.hasDefaultValue || lastParam.nullable) {
          optionalValues.removeAt(lastIndex);
        } else {
          throw StateError(
            "Invalid optional parameter value: $optionalValues != ${this.optionalParameters}",
          );
        }
      }
    }

    if (namedValues.isNotEmpty) {
      for (var k in namedValues.keys.toList(growable: false)) {
        var p = namedParameters[k]!;
        Object? value = namedValues[k];

        var isAbsent =
            value.isAbsentParameterValue || value.isUnresolvedParameterValue;

        if ((value == null || isAbsent) && p.isOmittable) {
          namedValues.remove(k);
        } else if (isAbsent) {
          throw StateError(
            "Required named parameter `${p.name}` "
            "${p.hasJsonNameAlias ? '(jsonName: p.jsonName)' : ''} "
            "for `MethodInvocation[${classReflection.classType}.$name]`: $p",
          );
        }
      }
    }

    _removeAbsentParameterValue(normalValues);
    _removeAbsentParameterValue(optionalValues);

    var normalParametersValues = normalValues.map((e) => e.value).toList();
    var optionalParametersValues = optionalValues.map((e) => e.value).toList();

    return MethodInvocation<O>.withPositionalParametersNames(
      classReflection,
      classReflection.classType,
      name,
      positionalParametersNames,
      normalParametersValues,
      optionalParametersValues,
      namedValues,
    );
  }

  void _removeAbsentParameterValue(List<MapEntry<String, Object?>> parameters) {
    for (var i = parameters.length - 1; i >= 0; --i) {
      var entry = parameters[i];
      var value = entry.value;
      var isAbsent =
          value.isAbsentParameterValue || value.isUnresolvedParameterValue;
      if (isAbsent) {
        parameters[i] = MapEntry<String, Object?>(entry.key, null);
      }
    }
  }

  bool _hasUnresolvedParameterValue(Iterable parameters) => parameters.any((e) {
    Object? val = e is MapEntry ? e.value : e;
    if (val.isUnresolvedParameterValue) {
      return true;
    } else if (val is Iterable) {
      return _hasUnresolvedParameterValue(val);
    } else if (val is Map) {
      return _hasUnresolvedParameterValue(val.values);
    } else {
      return false;
    }
  });

  bool _hasUnresolvedParameterValueRequired(Iterable parameters) =>
      parameters.any((e) {
        Object? val = e is MapEntry ? e.value : e;
        if (val.isUnresolvedParameterValueRequired) {
          return true;
        } else if (val is Iterable) {
          return _hasUnresolvedParameterValueRequired(val);
        } else if (val is Map) {
          return _hasUnresolvedParameterValueRequired(val.values);
        } else {
          return false;
        }
      });

  /// Invoke this method.
  R invoke(
    Iterable<Object?>? positionalArguments, [
    Map<Symbol, Object?>? namedArguments,
  ]) {
    try {
      return Function.apply(
        _function,
        positionalArguments?.toList(),
        namedArguments,
      );
    } catch (_) {
      print(
        'Error invoking:\n'
        '  - FunctionReflection: $this\n'
        '  - _function: $_function\n'
        '  - positionalArguments: $positionalArguments\n'
        '  - namedArguments: $namedArguments\n',
      );
      rethrow;
    }
  }

  @override
  int compareTo(FunctionReflection other) {
    var cmp = normalParameters.length.compareTo(other.normalParameters.length);
    if (cmp == 0) {
      cmp = optionalParameters.length.compareTo(
        other.optionalParameters.length,
      );
      if (cmp == 0) {
        cmp = namedParameters.length.compareTo(other.namedParameters.length);
      }
    }
    return cmp;
  }
}

/// Base class for static methods and constructors.
abstract class StaticFunctionReflection<O, R> extends FunctionReflection<O, R> {
  StaticFunctionReflection(
    super.classReflection,
    super.declaringType,
    super.name,
    super.returnType,
    super.returnNullable,
    super.normalParameters,
    super.optionalParameters,
    super.namedParameters,
    super.annotations,
  );

  @override
  bool get isStatic => true;
}

extension _ObjectExtension on Object? {
  bool get isAbsentParameterValue =>
      this == absentParameterValue || this == absentParameterValueRequired;

  bool get isUnresolvedParameterValue =>
      this == unresolvedParameterValue ||
      this == unresolvedParameterValueRequired;

  bool get isUnresolvedParameterValueRequired =>
      this == unresolvedParameterValueRequired;

  String get asStringSimple {
    var val = this;

    if (val.isPrimitiveValue) {
      return '$val';
    } else if (val is Iterable) {
      return '(${val.runtimeType})[${val.map((e) => (e as Object?).asStringSimple).join(', ')}]';
    } else if (val is Map) {
      return '(${val.runtimeType}){${val.entries.map((e) => e.asStringSimple).join(', ')}}';
    } else {
      if (val is _UnresolvedParameterValue || val is _AbsentParameterValue) {
        return '$val';
      }
      return '<Type:${val.runtimeType}>';
    }
  }
}

extension _MapEntryExtension<K, V> on MapEntry<K, V> {
  String get asStringSimple => '$key=${value.asStringSimple}';
}

extension _IterableMapEntryExtension on Iterable<MapEntry> {
  String get asStringSimple => '[${map((e) => e.asStringSimple).join(', ')}]';
}

extension _ListStringExtension on List<String> {
  bool containsIgnoreCase(String s) => any((e) => equalsIgnoreAsciiCase(s, e));
}

typedef ConstructorReflectionAccessor = Function Function();

/// A direct call of a constructor, generated by `reflection_factory`.
///
/// [args] has one value per parameter, in [FunctionReflection.allParameters]
/// order: normal, optional positional, then named parameters.
typedef ConstructorInvoker<O> = O Function(List<dynamic> args);

class ConstructorReflection<O> extends StaticFunctionReflection<O, O> {
  final ConstructorReflectionAccessor constructorAccessor;

  /// Calls the constructor directly, without [Function.apply].
  /// - `null` for code generated by versions before `2.12.0`.
  ///
  /// See [invokeWith].
  final ConstructorInvoker<O>? invoker;

  ConstructorReflection(
    ClassReflection<O> classReflection,
    Type declaringType,
    String name,
    this.constructorAccessor,
    List<ParameterReflection>? normalParameters,
    List<ParameterReflection>? optionalParameters,
    Map<String, ParameterReflection>? namedParameters,
    List<Object>? annotations, {
    Type? type,
    this.invoker,
  }) : super(
         classReflection,
         declaringType,
         name,
         TypeReflection(type ?? O),
         false,
         normalParameters,
         optionalParameters,
         namedParameters,
         annotations,
       );

  Function? _constructor;

  Function get constructor => _constructor ??= constructorAccessor();

  @override
  Function get _function => constructor;

  bool get isNamed => name.isNotEmpty;

  bool get isDefaultConstructor => name.isEmpty && hasNoParameters;

  /// The [invoker] argument of an omitted optional or named parameter:
  /// the generated [invoker] passes the parameter's default value instead,
  /// written in its code, so it has the parameter's type (e.g. `0.0` for
  /// `double x = 0`, not the `int` of [ParameterReflection.defaultValue]).
  static const Object absentArgument = _AbsentArgument();

  /// The [invoker] value of an omittable parameter: [defaultValue] when [arg]
  /// is [absentArgument], otherwise [arg] cast to [T].
  ///
  /// The generated [invoker] calls it with the parameter's type as [T], so the
  /// default value written in its code is typed in that context (`0.0` for
  /// `double x = 0`). A call, rather than an inline conditional expression,
  /// keeps the generated code cheap to format.
  static T argOrDefault<T>(Object? arg, T defaultValue) =>
      identical(arg, absentArgument) ? defaultValue : arg as T;

  /// Invokes this constructor with the parameters of [methodInvocation].
  ///
  /// Calls [invoker] when available, otherwise [constructor] through
  /// [Function.apply]. Omitted optional and named parameters are passed to
  /// [invoker] as [absentArgument], and take their default values.
  O invokeWith(MethodInvocation methodInvocation) {
    final invoker = this.invoker;
    if (invoker != null) {
      final args = _invokerArguments(methodInvocation);
      if (args != null) {
        return invoker(args);
      }
    }
    return methodInvocation.invoke(constructor);
  }

  /// Returns [methodInvocation] parameters as [invoker] arguments,
  /// or `null` if they don't fit this constructor's parameters
  /// (left to [Function.apply], so it reports them as it always has).
  List<dynamic>? _invokerArguments(MethodInvocation methodInvocation) {
    final normalParameters = this.normalParameters;
    final optionalParameters = this.optionalParameters;
    final namedParameters = this.namedParameters;

    final normalValues = methodInvocation.normalParameters;
    final optionalValues = methodInvocation.optionalParameters ?? const [];
    final namedValues = methodInvocation.namedParameters ?? const {};

    if (normalValues.length != normalParameters.length ||
        optionalValues.length > optionalParameters.length ||
        namedValues.length > namedParameters.length) {
      return null;
    }

    final args = List<dynamic>.filled(
      normalParameters.length +
          optionalParameters.length +
          namedParameters.length,
      null,
    );

    var i = 0;

    for (final v in normalValues) {
      args[i++] = v;
    }

    for (var j = 0; j < optionalParameters.length; ++j) {
      args[i++] = j < optionalValues.length
          ? optionalValues[j]
          : absentArgument;
    }

    var namedFound = 0;
    for (final e in namedParameters.entries) {
      final k = e.key;
      if (namedValues.containsKey(k)) {
        args[i++] = namedValues[k];
        ++namedFound;
      } else if (e.value.required) {
        // A missing `required` named parameter:
        return null;
      } else {
        args[i++] = absentArgument;
      }
    }

    // Unknown named parameters:
    if (namedFound != namedValues.length) return null;

    return args;
  }

  bool? _canInvokeFromResolvedMap;

  /// Whether [_resolvedMapArguments] can build the [invoker] arguments:
  /// constructors with optional positional parameters, or of classes
  /// with JSON name aliases, take the [MethodInvocation] path.
  bool get canInvokeFromResolvedMap => _canInvokeFromResolvedMap ??=
      invoker != null &&
      optionalParameters.isEmpty &&
      !classReflection.hasJsonNameAlias;

  /// The [invoker] arguments of constructor [c] (a
  /// [canInvokeFromResolvedMap] one) from [map]: by [_resolvedMapArguments],
  /// or by [_revivedMapArguments] with a [fieldValueResolver].
  ///
  /// Returns `null` when they can't be built, leaving them to
  /// [methodInvocationFromMap], including when [fieldNameResolver] or
  /// [fieldValueResolver] throws (the [MethodInvocation] path handles it as
  /// it always has).
  ///
  /// The helpers of this direct path are static: compiled to JavaScript, a
  /// static function doesn't check its parameters types on each call, as an
  /// instance method does (without `--omit-implicit-checks`).
  static List<dynamic>? _directArguments(
    ConstructorReflection c,
    Map<String, Object?> map,
    FieldNameResolver? fieldNameResolver,
    FieldValueResolver? fieldValueResolver,
  ) {
    final nameResolver =
        identical(fieldNameResolver, ClassReflection._exactFieldNameResolver)
        ? null
        : fieldNameResolver;

    try {
      return fieldValueResolver == null
          ? _resolvedMapArguments(c, map, nameResolver)
          : _revivedMapArguments(c, map, nameResolver, fieldValueResolver);
    } catch (_) {
      return null;
    }
  }

  /// Builds [invoker] arguments of [c] straight from [map], with the same
  /// values as [methodInvocationFromMap] without a `reviver` (passed to
  /// [invokeWith]):
  /// - A normal parameter takes its [map] value, `null` when absent (as
  ///   [methodInvocation] passes an absent normal parameter).
  /// - A named parameter that is absent or `null` is omitted when
  ///   [ParameterReflection.isOmittable] (the same rule as
  ///   [methodInvocation]); otherwise a `null` value is passed as it is.
  ///
  /// Returns `null` when [map] lacks a named parameter that can't be omitted,
  /// leaving the error to [methodInvocationFromMap].
  static List<dynamic>? _resolvedMapArguments(
    ConstructorReflection c,
    Map<String, Object?> map,
    FieldNameResolver? nameResolver,
  ) {
    final normalParameters = c.normalParameters;
    final namedParameters = c.namedParameters;

    final args = List<dynamic>.filled(
      normalParameters.length + namedParameters.length,
      null,
    );

    var i = 0;

    for (final p in normalParameters) {
      var pName = p.name;
      if (nameResolver != null) {
        pName = nameResolver(pName, map) ?? pName;
      }
      // An absent normal parameter is passed as `null`:
      args[i++] = map[pName];
    }

    for (final p in namedParameters.values) {
      var pName = p.name;
      if (nameResolver != null) {
        pName = nameResolver(pName, map) ?? pName;
      }

      final val = map[pName];
      if (val != null) {
        args[i++] = val;
      } else if (p.isOmittable) {
        args[i++] = absentArgument;
      } else if (map.containsKey(pName)) {
        args[i++] = null;
      } else {
        return null;
      }
    }

    return args;
  }

  /// Builds [invoker] arguments from [map] values revived by [reviver], with
  /// the same values as [methodInvocationFromMap] with that `reviver`
  /// (passed to [invokeWith]). The [reviver] is called once per parameter,
  /// with the parameter's name, its [map] value and its type.
  ///
  /// Returns `null`, leaving the parameters to [methodInvocationFromMap], when
  /// a value is unresolved: a non-null [map] value the [reviver] resolves to
  /// `null`, or an entity list with a `null` element (the [MethodInvocation]
  /// path resolves them again, then reports them), and when [map] lacks a
  /// named parameter that can't be omitted.
  static List<dynamic>? _revivedMapArguments(
    ConstructorReflection c,
    Map<String, Object?> map,
    FieldNameResolver? nameResolver,
    FieldValueResolver reviver,
  ) {
    final normalParameters = c.normalParameters;
    final namedParameters = c.namedParameters;

    final args = List<dynamic>.filled(
      normalParameters.length + namedParameters.length,
      null,
    );

    var i = 0;

    for (final p in normalParameters) {
      final val = _revivedValue(p, map, nameResolver, reviver);
      if (identical(val, _unresolvedRevivedValue)) return null;
      // An absent or `null` normal parameter is passed as `null`:
      args[i++] = identical(val, _absentRevivedValue) ? null : val;
    }

    for (final p in namedParameters.values) {
      final val = _revivedValue(p, map, nameResolver, reviver);
      if (identical(val, _unresolvedRevivedValue)) return null;

      final absent = identical(val, _absentRevivedValue);

      if (val != null && !absent) {
        args[i++] = val;
      } else if (p.isOmittable) {
        args[i++] = absentArgument;
      } else if (absent) {
        return null;
      } else {
        args[i++] = null;
      }
    }

    return args;
  }

  /// The value of parameter [p] for [_revivedMapArguments]:
  /// - [_unresolvedRevivedValue] when it's unresolved.
  /// - [_absentRevivedValue] when [map] lacks it (and [reviver] gives `null`).
  /// - Otherwise the revived value, `null` included.
  static Object? _revivedValue(
    ParameterReflection p,
    Map<String, Object?> map,
    FieldNameResolver? nameResolver,
    FieldValueResolver reviver,
  ) {
    final name = p.name;

    var key = name;
    if (nameResolver != null) {
      key = nameResolver(key, map) ?? key;
    }

    final contains = map.containsKey(key);
    final val = contains ? map[key] : null;

    final type = p.type;
    final valRevived = reviver(name, val, type);

    if (valRevived != null) {
      if (valRevived is List &&
          type.isListEntity &&
          valRevived.any((e) => e == null)) {
        return _unresolvedRevivedValue;
      }
      return valRevived;
    }

    if (!contains) {
      return _absentRevivedValue;
    } else if (val != null) {
      return _unresolvedRevivedValue;
    } else {
      return null;
    }
  }

  // Private sentinels, so no value a `reviver` returns is taken for them:
  static final Object _unresolvedRevivedValue = Object();
  static final Object _absentRevivedValue = Object();

  /// Returns the [JsonAnnotation] of this constructor.
  ///
  /// See [JsonConstructor].
  List<JsonAnnotation> get jsonAnnotations =>
      annotations.whereType<JsonAnnotation>().toList();

  /// Returns the [JsonConstructor] of this field.
  List<JsonConstructor> get jsonConstructorAnnotations =>
      jsonAnnotations.whereType<JsonConstructor>().toList();

  bool? _hasJsonConstructor;

  /// Returns `true` if this constructor has a [JsonConstructor] annotation.
  bool get hasJsonConstructor =>
      _hasJsonConstructor ??= jsonConstructorAnnotations.isNotEmpty;

  bool? _hasJsonConstructorMandatory;

  /// Returns `true` if this constructor has a [JsonConstructor.mandatory] annotation.
  bool get hasJsonConstructorMandatory => _hasJsonConstructorMandatory ??=
      jsonConstructorAnnotations.any((e) => e.mandatory);

  @override
  String toString() {
    return 'ConstructorReflection{ '
        'class: $className, '
        'name: $name, '
        'normalParameters: $normalParameters, '
        'optionalParameters: $optionalParameters, '
        'namedParameters: $namedParameters '
        '}';
  }
}

typedef MethodReflectionAccessor<O> = Function Function(O? obj);

/// A class method reflection.
class MethodReflection<O, R> extends FunctionReflection<O, R> {
  final MethodReflectionAccessor<O> methodAccessor;

  /// The associated object ([O]) of this method.
  /// `null` for static methods.
  final O? object;

  @override
  bool get isStatic => false;

  MethodReflection(
    ClassReflection<O> classReflection,
    Type declaringType,
    String name,
    TypeReflection? returnType,
    bool returnNullable,
    this.methodAccessor,
    this.object,
    List<ParameterReflection>? normalParameters,
    List<ParameterReflection>? optionalParameters,
    Map<String, ParameterReflection>? namedParameters,
    List<Object>? annotations,
  ) : super(
        classReflection,
        declaringType,
        name,
        returnType,
        returnNullable,
        normalParameters,
        optionalParameters,
        namedParameters,
        annotations,
      );

  MethodReflection._(
    ClassReflection<O> classReflection,
    Type declaringType,
    String name,
    TypeReflection? returnType,
    bool returnNullable,
    this.methodAccessor,
    this.object,
    List<ParameterReflection> normalParameters,
    List<ParameterReflection> optionalParameters,
    Map<String, ParameterReflection> namedParameters,
    List<Object> annotations,
  ) : super._(
        classReflection,
        declaringType,
        name,
        returnType,
        returnNullable,
        normalParameters,
        optionalParameters,
        namedParameters,
        annotations,
      );

  /// Returns a new instance that references [object].
  MethodReflection<O, R> withObject(O object) =>
      MethodReflection<O, R>._(
          classReflection,
          declaringType,
          name,
          returnType,
          returnNullable,
          methodAccessor,
          object,
          normalParameters,
          optionalParameters,
          namedParameters,
          annotations,
        )
        .._allJsonParametersNames = _allJsonParametersNames
        .._allParameters = _allParameters
        .._allParametersNames = _allParametersNames
        .._hasJsonNameAlias = _hasJsonNameAlias
        .._namedParametersNames = _namedParametersNames
        .._normalParametersNames = _normalParametersNames
        .._normalParametersTypeReflection = _normalParametersTypeReflection
        .._normalParametersTypes = _normalParametersTypes
        .._optionalParametersNames = _optionalParametersNames
        .._optionalParametersTypeReflection = _optionalParametersTypeReflection
        .._optionalParametersTypes = _optionalParametersTypes
        .._positionalParametersNames = _positionalParametersNames;

  Function? _method;

  Function get method => _method ??= methodAccessor(object);

  @override
  Function get _function => method;

  @override
  String toString() =>
      'MethodReflection{ class: $className, name: $name, returnType: ${returnNullable ? '$returnType?' : '$returnType'}, static: $isStatic, normalParameters: $normalParameters, optionalParameters: $optionalParameters, namedParameters: $namedParameters }${object != null ? '<$object>' : ''}';
}

typedef StaticMethodReflectionAccessor = Function Function();

/// A class static-method reflection.
class StaticMethodReflection<O, R> extends StaticFunctionReflection<O, R> {
  final StaticMethodReflectionAccessor methodAccessor;

  StaticMethodReflection(
    ClassReflection<O> classReflection,
    Type declaringType,
    String name,
    TypeReflection? returnType,
    bool returnNullable,
    this.methodAccessor,
    List<ParameterReflection>? normalParameters,
    List<ParameterReflection>? optionalParameters,
    Map<String, ParameterReflection>? namedParameters,
    List<Object>? annotations,
  ) : super(
        classReflection,
        declaringType,
        name,
        returnType,
        returnNullable,
        normalParameters,
        optionalParameters,
        namedParameters,
        annotations,
      );

  Function? _method;

  Function get method => _method ??= methodAccessor();

  @override
  Function get _function => method;

  @override
  String toString() =>
      'StaticMethodReflection{ class: $className, name: $name, returnType: ${returnNullable ? '$returnType?' : '$returnType'}, static: $isStatic, normalParameters: $normalParameters, optionalParameters: $optionalParameters, namedParameters: $namedParameters }';
}

/// Represents a method invocation parameters.
class MethodInvocation<T> {
  /// The generated [Reflection] instance that resolves this method.
  /// - Required to resolve named parameter [Symbol]s using [Reflection.getSymbol].
  final Reflection<T> reflection;

  /// The class [Type] of this invocation parameters.
  final Type classType;

  /// The method name of this invocation parameters.
  final String methodName;

  /// The normal positional parameters of the related method.
  final List normalParameters;

  /// The optional positional parameters of the related method.
  final List? optionalParameters;

  /// The named parameters of the related method.
  final Map<String, dynamic>? namedParameters;

  /// The list of positional parameters names.
  /// - Needed for [parametersToMap].
  final List<String>? positionalParametersNames;

  MethodInvocation(
    this.reflection,
    this.classType,
    this.methodName,
    this.normalParameters, [
    this.optionalParameters,
    this.namedParameters,
  ]) : positionalParametersNames = null;

  /// Constructor with [positionalParametersNames].
  /// See [parametersToMap].
  MethodInvocation.withPositionalParametersNames(
    this.reflection,
    this.classType,
    this.methodName,
    this.positionalParametersNames,
    this.normalParameters, [
    this.optionalParameters,
    this.namedParameters,
  ]);

  /// The positional arguments, derived from [normalParameters] and [optionalParameters].
  /// Used by [invoke].
  ///
  /// - See: [Function.apply].
  List<dynamic> get positionalArguments {
    var optionalParameters = this.optionalParameters;

    var args = optionalParameters == null || optionalParameters.isEmpty
        ? normalParameters
        : [...normalParameters, ...optionalParameters];

    return args;
  }

  /// The named arguments, derived from [namedParameters].
  /// Used by [invoke].
  ///
  /// - See: [Function.apply].
  Map<Symbol, dynamic>? get namedArguments {
    var namedParameters = this.namedParameters;
    if (namedParameters == null || namedParameters.isEmpty) {
      return null;
    }

    var args = namedParameters.map((key, value) {
      var symbol = reflection.getSymbol(key) ?? Symbol(key);
      return MapEntry(symbol, value);
    });

    return args;
  }

  /// Invokes the [Function] [f] with [positionalArguments] and [namedArguments].
  R invoke<R>(Function f) =>
      Function.apply(f, positionalArguments, namedArguments);

  /// Return all parameters as a [Map] with of parameters names and values.
  ///
  /// See [positionalParametersNames].
  Map<String, dynamic> parametersToMap() {
    var map = <String, dynamic>{...?namedParameters};

    var positionalParametersNames =
        this.positionalParametersNames ?? <String>[];

    for (var i = 0; i < normalParameters.length; ++i) {
      var val = normalParameters[i];
      var name = i < positionalParametersNames.length
          ? positionalParametersNames[i]
          : 'arg_$i';
      map[name] = val;
    }

    var optionalParameters = this.optionalParameters;
    if (optionalParameters != null) {
      var pIdxOffset = normalParameters.length;

      for (var i = 0; i < optionalParameters.length; ++i) {
        var val = optionalParameters[i];
        var pIdx = pIdxOffset + i;
        var name = pIdx < positionalParametersNames.length
            ? positionalParametersNames[pIdx]
            : 'arg_$pIdx';
        map[name] = val;
      }
    }

    return map;
  }

  @override
  String toString() {
    return 'MethodInvocation{normalParameters: $normalParameters, optionalParameters: $optionalParameters, namedParameters: $namedParameters}';
  }
}

/// [Error] thrown when [MethodInvocation] can't be defined due to
/// an unresolved parameter value.
class UnresolvedParameterError extends Error {
  final FunctionReflection function;
  final List<MapEntry<String, Object?>> normalValues;
  final List<MapEntry<String, Object?>> optionalValues;
  final Map<String, dynamic> namedValues;

  UnresolvedParameterError(
    this.function,
    this.normalValues,
    this.optionalValues,
    this.namedValues,
  );

  String get message =>
      "${function is ConstructorReflection ? 'Constructor' : 'Method'}[${function.className}.${function.name}] Unresolved parameter value> "
      "normal: ${normalValues.asStringSimple} ; "
      "optional: ${optionalValues.asStringSimple} ; "
      "named: ${namedValues.entries.asStringSimple}";

  @override
  String toString() => message;
}

final ListEquality<TypeReflection> _listEqualityTypeReflection =
    ListEquality<TypeReflection>();

final MapEquality<String, Type> _mapEqualityType = MapEquality<String, Type>(
  values: TypeEquality(),
);

final MapEquality<String, Type> _mapEquivalencyType = MapEquality<String, Type>(
  values: TypeEquivalency(),
);
