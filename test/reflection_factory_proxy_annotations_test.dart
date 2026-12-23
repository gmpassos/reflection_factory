import 'package:reflection_factory/reflection_factory.dart';
import 'package:test/test.dart';

import 'src/proxy_annotations_fixture.dart';

/// Records the calls received from a [ClassProxyDelegateListener].
class _TargetListener implements ClassProxyListener<dynamic> {
  final calls = <(String, ClassProxyMethodInfo?)>[];

  @override
  Object? onCall(
    dynamic instance,
    String methodName,
    Map<String, dynamic> parameters,
    TypeReflection? returnType,
  ) {
    calls.add((methodName, ClassProxyMethodInfo.of(parameters)));
    return 1;
  }
}

void main() {
  group('ClassProxy.forwardAnnotations', () {
    test('annotated parameters (also through a constant)', () {
      var proxy = VaultProxy()..response = 7;

      expect(proxy.open(7, 'abc', hint: 'x'), equals(7));
      expect(proxy.calls, equals(['open{id: 7, code: abc, hint: x}']));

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
      expect(info.toString(), contains('code: {Secret}'));
    });

    test('annotated method, through a subtype', () async {
      var proxy = VaultProxy()..response = true;

      expect(await proxy.close('done'), isTrue);
      expect(proxy.calls, equals(['close{reason: done}']));

      var info = proxy.lastMethodInfo!;
      expect(info.annotations, equals({'Secret'}));
      expect(info.hasAnnotation('Secret'), isTrue);
      expect(info.parametersAnnotations, isEmpty);
    });

    test('annotated method and parameter, returning void', () {
      var proxy = VaultProxy()..lock('joe', 'abc');

      expect(proxy.calls, equals(['lock{who: joe, code: abc}']));

      var info = proxy.lastMethodInfo!;
      expect(info.annotations, equals({'Secret'}));
      // `Note` isn't forwarded:
      expect(info.parametersAnnotations.keys, equals(['code']));
    });

    test('method without a forwarded annotation', () {
      var proxy = VaultProxy()..response = '#1';

      expect(proxy.describe(1), equals('#1'));
      expect(proxy.calls, equals(['describe{id: 1}']));
      expect(proxy.lastMethodInfo, isNull);
    });

    test('another type with the same name: not forwarded', () {
      var proxy = VaultProxy()..response = 3;

      expect(proxy.count('gold'), equals(3));
      expect(proxy.lastMethodInfo, isNull);
    });

    test(r'names with `$`', () {
      var proxy = VaultProxy()..tag$('x');

      expect(proxy.calls, equals([r'tag${name$: x}']));
      expect(
        proxy.lastMethodInfo?.parametersAnnotations,
        equals({
          r'name$': {r'Tag$'},
        }),
      );
    });

    test('not configured', () {
      var target = _TargetListener();

      expect(VaultPlainProxy(target).open(7, 'abc'), equals(1));
      expect(target.calls, equals([('open', null)]));
    });

    test('ClassProxyDelegateListener: passes the annotations', () {
      var target = _TargetListener();

      expect(VaultDelegateProxy(target).open(7, 'abc'), equals(1));

      var (methodName, info) = target.calls.single;
      expect(methodName, equals('open'));
      expect(
        info?.parametersWithAnnotation('Secret'),
        equals({'code', 'hint'}),
      );
    });

    test('an overridden `onCall` intercepts all the calls', () {
      var target = _TargetListener();
      var proxy = VaultInterceptorProxy(target);

      expect(proxy.open(7, 'abc'), equals(1));
      expect(proxy.count('gold'), equals(1));

      expect(proxy.intercepted, equals(['open', 'count']));

      expect(target.calls.map((e) => e.$1), equals(['open', 'count']));
      expect(target.calls[0].$2, isNotNull);
      expect(target.calls[1].$2, isNull);
    });
  });

  test('ClassProxyMethodInfo.attachTo: only to that `Map`', () {
    const info = ClassProxyMethodInfo(annotations: {'Secret'});

    var parameters = <String, dynamic>{'a': 1};
    expect(ClassProxyMethodInfo.of(parameters), isNull);

    expect(info.attachTo(parameters), same(parameters));
    expect(ClassProxyMethodInfo.of(parameters), same(info));
    expect(parameters, equals({'a': 1}));

    var copy = {...parameters};
    expect(ClassProxyMethodInfo.of(copy), isNull);
  });
}
