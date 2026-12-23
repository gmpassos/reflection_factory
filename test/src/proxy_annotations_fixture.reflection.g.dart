//
// GENERATED CODE - DO NOT MODIFY BY HAND!
// BUILDER: reflection_factory/2.16.0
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

part of 'proxy_annotations_fixture.dart';

typedef __TR<T> = TypeReflection<T>;
typedef __TI<T> = TypeInfo<T>;
typedef __PR = ParameterReflection;

Symbol? _getSymbol(String? key) => null;

Future<T> __retFut$<T>(Object? o) => ClassProxy.returnFuture<T>(o);

T __retVal$<T>(Object? o) => ClassProxy.returnValue<T>(o);

extension VaultDelegateProxy$reflectionProxy on VaultDelegateProxy {
  int open(int id, String code, {String? hint}) {
    var ret = onCall(
      this,
      'open',
      <String, dynamic>{'id': id, 'code': code, 'hint': hint},
      __TR.tInt,
      methodInfo: const ClassProxyMethodInfo(
        parametersAnnotations: <String, Set<String>>{
          'code': <String>{'Secret'},
          'hint': <String>{'Secret'},
        },
      ),
    );
    return __retVal$<int>(ret);
  }

  Future<bool> close(String reason) {
    var ret = onCall(
      this,
      'close',
      <String, dynamic>{'reason': reason},
      __TR.tFutureBool,
      methodInfo: const ClassProxyMethodInfo(annotations: <String>{'Secret'}),
    );
    return __retFut$<bool>(ret);
  }

  void lock(String who, String code) {
    onCall(
      this,
      'lock',
      <String, dynamic>{'who': who, 'code': code},
      __TR.tVoid,
      methodInfo: const ClassProxyMethodInfo(
        annotations: <String>{'Secret'},
        parametersAnnotations: <String, Set<String>>{
          'code': <String>{'Secret'},
        },
      ),
    );
  }

  String describe(int id) {
    var ret = onCall(this, 'describe', <String, dynamic>{
      'id': id,
    }, __TR.tString);
    return __retVal$<String>(ret);
  }

  int count(String kind) {
    var ret = onCall(this, 'count', <String, dynamic>{'kind': kind}, __TR.tInt);
    return __retVal$<int>(ret);
  }

  void tag$(String name$) {
    onCall(this, 'tag\$', <String, dynamic>{'name\$': name$}, __TR.tVoid);
  }
}

extension VaultInterceptorProxy$reflectionProxy on VaultInterceptorProxy {
  int open(int id, String code, {String? hint}) {
    var ret = onCall(
      this,
      'open',
      <String, dynamic>{'id': id, 'code': code, 'hint': hint},
      __TR.tInt,
      methodInfo: const ClassProxyMethodInfo(
        parametersAnnotations: <String, Set<String>>{
          'code': <String>{'Secret'},
          'hint': <String>{'Secret'},
        },
      ),
    );
    return __retVal$<int>(ret);
  }

  Future<bool> close(String reason) {
    var ret = onCall(
      this,
      'close',
      <String, dynamic>{'reason': reason},
      __TR.tFutureBool,
      methodInfo: const ClassProxyMethodInfo(annotations: <String>{'Secret'}),
    );
    return __retFut$<bool>(ret);
  }

  void lock(String who, String code) {
    onCall(
      this,
      'lock',
      <String, dynamic>{'who': who, 'code': code},
      __TR.tVoid,
      methodInfo: const ClassProxyMethodInfo(
        annotations: <String>{'Secret'},
        parametersAnnotations: <String, Set<String>>{
          'code': <String>{'Secret'},
        },
      ),
    );
  }

  String describe(int id) {
    var ret = onCall(this, 'describe', <String, dynamic>{
      'id': id,
    }, __TR.tString);
    return __retVal$<String>(ret);
  }

  int count(String kind) {
    var ret = onCall(this, 'count', <String, dynamic>{'kind': kind}, __TR.tInt);
    return __retVal$<int>(ret);
  }

  void tag$(String name$) {
    onCall(this, 'tag\$', <String, dynamic>{'name\$': name$}, __TR.tVoid);
  }
}

extension VaultPlainProxy$reflectionProxy on VaultPlainProxy {
  int open(int id, String code, {String? hint}) {
    var ret = onCall(this, 'open', <String, dynamic>{
      'id': id,
      'code': code,
      'hint': hint,
    }, __TR.tInt);
    return __retVal$<int>(ret);
  }

  Future<bool> close(String reason) {
    var ret = onCall(this, 'close', <String, dynamic>{
      'reason': reason,
    }, __TR.tFutureBool);
    return __retFut$<bool>(ret);
  }

  void lock(String who, String code) {
    onCall(this, 'lock', <String, dynamic>{
      'who': who,
      'code': code,
    }, __TR.tVoid);
  }

  String describe(int id) {
    var ret = onCall(this, 'describe', <String, dynamic>{
      'id': id,
    }, __TR.tString);
    return __retVal$<String>(ret);
  }

  int count(String kind) {
    var ret = onCall(this, 'count', <String, dynamic>{'kind': kind}, __TR.tInt);
    return __retVal$<int>(ret);
  }

  void tag$(String name$) {
    onCall(this, 'tag\$', <String, dynamic>{'name\$': name$}, __TR.tVoid);
  }
}

extension VaultProxy$reflectionProxy on VaultProxy {
  int open(int id, String code, {String? hint}) {
    var ret = onCall(
      this,
      'open',
      <String, dynamic>{'id': id, 'code': code, 'hint': hint},
      __TR.tInt,
      methodInfo: const ClassProxyMethodInfo(
        parametersAnnotations: <String, Set<String>>{
          'code': <String>{'Secret'},
          'hint': <String>{'Secret'},
        },
      ),
    );
    return __retVal$<int>(ret);
  }

  Future<bool> close(String reason) {
    var ret = onCall(
      this,
      'close',
      <String, dynamic>{'reason': reason},
      __TR.tFutureBool,
      methodInfo: const ClassProxyMethodInfo(annotations: <String>{'Secret'}),
    );
    return __retFut$<bool>(ret);
  }

  void lock(String who, String code) {
    onCall(
      this,
      'lock',
      <String, dynamic>{'who': who, 'code': code},
      __TR.tVoid,
      methodInfo: const ClassProxyMethodInfo(
        annotations: <String>{'Secret'},
        parametersAnnotations: <String, Set<String>>{
          'code': <String>{'Secret'},
        },
      ),
    );
  }

  String describe(int id) {
    var ret = onCall(this, 'describe', <String, dynamic>{
      'id': id,
    }, __TR.tString);
    return __retVal$<String>(ret);
  }

  int count(String kind) {
    var ret = onCall(this, 'count', <String, dynamic>{'kind': kind}, __TR.tInt);
    return __retVal$<int>(ret);
  }

  void tag$(String name$) {
    onCall(
      this,
      'tag\$',
      <String, dynamic>{'name\$': name$},
      __TR.tVoid,
      methodInfo: const ClassProxyMethodInfo(
        parametersAnnotations: <String, Set<String>>{
          'name\$': <String>{'Tag\$'},
        },
      ),
    );
  }
}
