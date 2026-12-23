import 'package:reflection_factory/reflection_factory.dart';

import 'proxy_annotations_other_fixture.dart' as other;

part 'proxy_annotations_fixture.reflection.g.dart';

class Secret {
  const Secret();
}

/// A subtype of [Secret]: forwarded as [Secret].
class TopSecret extends Secret {
  const TopSecret();
}

/// Not in [ClassProxy.forwardAnnotations].
class Note {
  final String text;

  const Note(this.text);
}

/// A `$` in the name must be escaped in the generated code.
class Tag$ {
  const Tag$();
}

/// Annotations are also written as constants.
const secret = Secret();

/// The target class of the proxies below.
class Vault {
  int open(int id, @Secret() String code, {@secret String? hint}) => id;

  @TopSecret()
  Future<bool> close(String reason) async => true;

  @Secret()
  void lock(@Note('the user') String who, @Secret() String code) {}

  @Note('no secrets')
  String describe(@Note('its id') int id) => '#$id';

  /// Another type also named `Secret`: not forwarded.
  int count(@other.Secret() String kind) => 0;

  void tag$(@Tag$() String name$) {}
}

/// Records the calls, with the annotations.
@ClassProxy('Vault', forwardAnnotations: {Secret, Tag$})
class VaultProxy implements ClassProxyListener<VaultProxy> {
  final calls = <String>[];

  Object? response;

  ClassProxyMethodInfo? lastMethodInfo;

  @override
  Object? onCall(
    VaultProxy instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType, {
    ClassProxyMethodInfo? methodInfo,
  }) {
    calls.add('$methodName$parameters');
    lastMethodInfo = methodInfo;
    return response;
  }
}

/// No annotations forwarded (the default).
@ClassProxy('Vault')
class VaultPlainProxy extends ClassProxyDelegateListener<dynamic> {
  VaultPlainProxy(super.targetListener);
}

/// Delegates to another listener, with the annotations.
@ClassProxy('Vault', forwardAnnotations: {Secret})
class VaultDelegateProxy extends ClassProxyDelegateListener<dynamic> {
  VaultDelegateProxy(super.targetListener);
}

/// Overrides `onCall` and calls `super.onCall`: must intercept all the calls,
/// also the ones with annotations.
@ClassProxy('Vault', forwardAnnotations: {Secret})
class VaultInterceptorProxy extends ClassProxyDelegateListener<dynamic> {
  final intercepted = <String>[];

  VaultInterceptorProxy(super.targetListener);

  @override
  Object? onCall(
    dynamic instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType, {
    ClassProxyMethodInfo? methodInfo,
  }) {
    intercepted.add(methodName);
    return super.onCall(
      instance,
      methodName,
      parameters,
      returnType,
      methodInfo: methodInfo,
    );
  }
}
