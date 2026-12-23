import 'package:reflection_factory/reflection_factory.dart';
import 'package:test/test.dart';

import 'src/proxy_annotations_fixture.dart';

/// Records the calls received from a [ClassProxyDelegateListener].
class _InfoListener implements ClassProxyMethodInfoListener<dynamic> {
  final calls = <(String, ClassProxyMethodInfo?)>[];

  @override
  Object? onCall(
    dynamic instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
  ) {
    calls.add((methodName, null));
    return 1;
  }

  @override
  Object? onCallWithInfo(
    dynamic instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
    ClassProxyMethodInfo methodInfo,
  ) {
    calls.add((methodName, methodInfo));
    return 1;
  }
}

/// A listener without [ClassProxyMethodInfoListener].
class _SimpleListener implements ClassProxyListener<dynamic> {
  final calls = <String>[];

  @override
  Object? onCall(
    dynamic instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
  ) {
    calls.add('$methodName$parameters');
    return 1;
  }
}

void main() {
  group('ClassProxy.forwardAnnotations', () {
    test('annotated parameters (also through a constant)', () {
      var proxy = VaultProxy()..response = 7;

      expect(proxy.open(7, 'abc', hint: 'x'), equals(7));
      expect(
        proxy.calls,
        equals(['onCallWithInfo: open{id: 7, code: abc, hint: x}']),
      );

      var info = proxy.lastMethodInfo!;
      expect(info.annotations, isEmpty);
      expect(info.hasAnnotation('Secret'), isFalse);
      expect(
        info.parametersAnnotations,
        equals({
          'code': {'Secret'},
          'hint': {'Secret'},
        }),
      );
      expect(info.parametersWithAnnotation('Secret'), equals({'code', 'hint'}));
      expect(info.parametersWithAnnotation('Note'), isEmpty);
    });

    test('annotated method, through a subtype', () async {
      var proxy = VaultProxy()..response = true;

      expect(await proxy.close('done'), isTrue);
      expect(proxy.calls, equals(['onCallWithInfo: close{reason: done}']));

      var info = proxy.lastMethodInfo!;
      expect(info.annotations, equals({'Secret'}));
      expect(info.hasAnnotation('Secret'), isTrue);
      expect(info.parametersAnnotations, isEmpty);
    });

    test('annotated method and parameter, returning void', () {
      var proxy = VaultProxy()..lock('joe', 'abc');

      expect(
        proxy.calls,
        equals(['onCallWithInfo: lock{who: joe, code: abc}']),
      );

      var info = proxy.lastMethodInfo!;
      expect(info.annotations, equals({'Secret'}));
      // `Note` isn't forwarded:
      expect(info.parametersAnnotations.keys, equals(['code']));
    });

    test('method without a forwarded annotation: `onCall`', () {
      var proxy = VaultProxy()..response = '#1';

      expect(proxy.describe(1), equals('#1'));
      expect(proxy.calls, equals(['onCall: describe{id: 1}']));
      expect(proxy.lastMethodInfo, isNull);
    });

    test('listener without `onCallWithInfo`: `onCall`', () {
      var proxy = VaultSimpleProxy()..response = 7;

      expect(proxy.open(7, 'abc'), equals(7));
      expect(
        proxy.calls,
        equals(['onCall: open{id: 7, code: abc, hint: null}']),
      );
    });

    test('not configured: `onCall`', () {
      var target = _InfoListener();

      expect(VaultPlainProxy(target).open(7, 'abc'), equals(1));
      expect(target.calls, equals([('open', null)]));
    });

    test('ClassProxyDelegateListener: passes the annotations', () {
      var target = _InfoListener();

      expect(VaultDelegateProxy(target).open(7, 'abc'), equals(1));

      var (methodName, info) = target.calls.single;
      expect(methodName, equals('open'));
      expect(
        info?.parametersWithAnnotation('Secret'),
        equals({'code', 'hint'}),
      );
    });

    test('ClassProxyDelegateListener: target without `onCallWithInfo`', () {
      var target = _SimpleListener();

      expect(VaultDelegateProxy(target).open(7, 'abc'), equals(1));
      expect(target.calls, equals(['open{id: 7, code: abc, hint: null}']));
    });
  });
}
