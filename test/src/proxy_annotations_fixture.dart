import 'package:reflection_factory/reflection_factory.dart';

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
}

/// Records the calls, with the annotations.
@ClassProxy('Vault', forwardAnnotations: {Secret})
class VaultProxy implements ClassProxyMethodInfoListener<VaultProxy> {
  final calls = <String>[];

  Object? response;

  ClassProxyMethodInfo? lastMethodInfo;

  @override
  Object? onCall(
    VaultProxy instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
  ) {
    calls.add('onCall: $methodName$parameters');
    lastMethodInfo = null;
    return response;
  }

  @override
  Object? onCallWithInfo(
    VaultProxy instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
    ClassProxyMethodInfo methodInfo,
  ) {
    calls.add('onCallWithInfo: $methodName$parameters');
    lastMethodInfo = methodInfo;
    return response;
  }
}

/// A listener without [ClassProxyMethodInfoListener].
@ClassProxy('Vault', forwardAnnotations: {Secret})
class VaultSimpleProxy implements ClassProxyListener<VaultSimpleProxy> {
  final calls = <String>[];

  Object? response;

  @override
  Object? onCall(
    VaultSimpleProxy instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
  ) {
    calls.add('onCall: $methodName$parameters');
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
