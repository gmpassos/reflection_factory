@TestOn('vm')
@Tags(['build', 'slow'])
library;

import 'dart:io' as io;

import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:logging/logging.dart' show LogRecord, Level;
import 'package:reflection_factory/builder.dart';
import 'package:reflection_factory/src/reflection_factory_builder.dart';
import 'package:test/test.dart';

void _printToConsole(Object? o) {
  if (o == null) return;

  if (o is LogRecord && o.level >= Level.SEVERE) {
    io.stderr.write('$o\n');
  } else {
    io.stdout.write('$o\n');
  }
}

void main() {
  tearDown(() {
    // Increment this after each test so the next test has it's own package
    _pkgCacheCount++;
  });

  group('ReflectionBuilder', () {
    setUp(() {});

    test('NO Reflection: TestEmpty', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          import 'package:mime/mime.dart';
                
          class TestEmpty {}
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {},
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: TestEmpty', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          import 'package:mime/mime.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class TestEmpty {}
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      var res = await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains(
                  "Version _version = Version.parse('${ReflectionFactory.VERSION}')",
                ),
              ),
              allOf(
                contains('TestEmpty\$reflection'),
                contains('TestEmpty\$reflectionExtension'),
                isNot(
                  contains("Map<String, dynamic> getJsonFieldsVisibleValues("),
                ),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );

      expect(res.succeeded, isTrue);
    });

    test('EnableReflection: TestEmpty', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class \$TestSpecial {}
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      var res = await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains(
                  "Version _version = Version.parse('${ReflectionFactory.VERSION}')",
                ),
              ),
              allOf(
                contains('\$TestSpecial\$reflection'),
                contains('\$TestSpecial\$reflectionExtension'),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );

      expect(res.succeeded, isTrue);
    });

    test('EnableReflection: User', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          enum Axis {
            x, y, z;
            
            String get nameLC => name.toLowerCase();
            static int get length => values.length;
          }
          
          @EnableReflection()
          class User {
            @TestAnnotation(['static field', 'version'])
            static final double version = 1.0; 
            
            @TestAnnotation(['static method', 'version checker'])
            static bool isVersion(double ver, [double tolerance = 0.0]) => version == ver;
            
            @TestAnnotation(['field', 'email'])
            String? email ;
            @JsonField.hidden()
            String pass ;
            @JsonField.visible()
            bool enabled ;
            
            User(this.email, {required this.pass, this.enabled = true});
            
            @TestAnnotation(['field', 'eMail'])
            String? get eMail => email;
            
            bool get hasEmail => email != null;
            
            @TestAnnotation(['method', 'password checker'])
            bool checkPassword(
            @TestAnnotation(['parameter', 'pass'])
            String pass, {bool ignoreCase = false}) {
              if (ignoreCase) {
                return  this.pass.toLowerCase() == pass.toLowerCase();
              } else {
                return  this.pass == pass;
              } 
            }
            
            Map<String, dynamic> toJson() => {
              'email': email,
              'pass': pass,
            };
              
            V? getField<V extends Object>(String key, [V? def]) {
              switch (key) {
                case 'email':
                  return email as V?;
                case 'password':
                  return password as V?;
                default:
                  return null;
              }
            }
            
            void setField<V>(String key, V? value) {
              switch (key) {
                case 'email':
                  { email = value as String? ; break;}
                case 'password':
                  { password = value as String ; break;}
                default:
                  return;
              }
            }
            
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains(
                  "Version _version = Version.parse('${ReflectionFactory.VERSION}')",
                ),
              ),
              allOf(
                contains('User\$reflection'),
                contains('User\$reflectionExtension'),
              ),
              matches(
                RegExp(
                  r"'ignoreCase':\s*__PR\(\s*__TR.tBool\s*,\s*'ignoreCase'\s*,\s*false\s*,\s*false\s*,\s*false\s*\)",
                ),
              ),
              allOf(
                contains(
                  "TestAnnotation(['static method', 'version checker'])",
                ),
                contains("TestAnnotation(['method', 'password checker'])"),
                contains("TestAnnotation(['static field', 'version'])"),
                contains("TestAnnotation(['field', 'email'])"),
                contains("TestAnnotation(['parameter', 'pass'])"),
                isNot(
                  matches(
                    RegExp(
                      r'Object\?\s+toJson\(.*?\)\s+=>\s+reflection.toJson\(',
                    ),
                  ),
                ),
                matches(
                  RegExp(
                    r'Map<String, dynamic>\?\s+toJsonMap\(\{bool duplicatedEntitiesAsID = false\}\)\s+=>\s+reflection.toJsonMap\(duplicatedEntitiesAsID: duplicatedEntitiesAsID\)',
                  ),
                ),
              ),
              allOf(
                contains("JsonField.hidden()"),
                contains("JsonField.visible()"),
                contains("Map<String, dynamic> getJsonFieldsVisibleValues("),
                contains("case 'tojson':"),
                contains("case 'getfield':"),
                contains("case 'setfield':"),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: Domain', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'reflection/foo.g.dart';
          
          typedef Fx = bool Function(int x);
          
          @EnableReflection()
          class Domain {
            final String name;
            final String suffix;
          
            final Fx? fx;
            final bool Function()? extra;
          
            Domain.positional(this.name, this.suffix, [this.fx, this.extra]);
          
            Domain.named({required this.name, this.suffix = 'net', Fx? fx, this.extra}) : fx = fx;
            
            Domain.empty() : this('', '');
            
            Domain() : this('', '');
            
            bool callFx(int n, [Fx? f]) {
              f ??= fx ;
              return f(n);
            }
            
            bool callAllFx(int n, List<Fx> fxs) {
              for (var f in fxs) {
                f(n);
              }
            }
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/reflection/foo.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of '../foo.dart'"),
              ),
              allOf(
                contains('Domain\$reflection'),
                contains('Domain\$reflectionExtension'),
              ),
              allOf(
                contains('bool get hasDefaultConstructor => true;'),
                contains(
                  'Domain? createInstanceWithDefaultConstructor() => Domain();',
                ),
                contains('bool get hasEmptyConstructor => true;'),
                contains(
                  'Domain? createInstanceWithEmptyConstructor() => Domain.empty();',
                ),
                contains('bool get hasNoRequiredArgsConstructor => true;'),
                contains(
                  'Domain? createInstanceWithNoRequiredArgsConstructor() => Domain.empty();',
                ),
              ),
              matches(
                RegExp(
                  r"'suffix':\s*__PR\(\s*__TR.tString\s*,\s*'suffix'\s*,\s*false\s*,\s*false\s*,\s*'net'\s*\)",
                ),
              ),
              allOf(
                // Arguments are cast to their parameter types; an omitted
                // optional parameter takes the default written in the code:
                matches(
                  RegExp(
                    r'invoker:\s*\(a\)\s*=>\s*Domain\.positional\(\s*'
                    r'a\[0\] as String,\s*'
                    r'a\[1\] as String,\s*'
                    r'__argOr\$<Fx\?>\(a\[2\], null\),\s*'
                    r'__argOr\$<bool Function\(\)\?>\(a\[3\], null\),?\s*\)',
                  ),
                ),
                matches(
                  RegExp(
                    // Named arguments follow the emitted `namedParameters`
                    // order; a `required` one is never omitted:
                    r'invoker:\s*\(a\)\s*=>\s*Domain\.named\(\s*'
                    r'extra:\s*__argOr\$<bool Function\(\)\?>\(a\[0\], null\),\s*'
                    r'fx:\s*__argOr\$<Fx\?>\(a\[1\], null\),\s*'
                    r'name:\s*a\[2\] as String,\s*'
                    r"suffix:\s*__argOr\$<String>\(a\[3\], 'net'\),?\s*\)",
                  ),
                ),
                matches(RegExp(r'invoker:\s*\(a\)\s*=>\s*Domain\.empty\(\)')),
                matches(RegExp(r'invoker:\s*\(a\)\s*=>\s*Domain\(\)')),
              ),
              allOf(
                matches(
                  RegExp(
                    r"case 'callfx':.*?const <__PR>\[\s*__PR\(\s*__TR<Fx>\(Fx\), 'f', true, false\)\s*\]",
                    dotAll: true,
                  ),
                ),
                matches(
                  RegExp(
                    r"case 'callallfx':.*?__PR\(\s*__TR<List<Function>>\(\s*List, <__TI>\[__TI.tFunction\]\),\s*'fxs',\s*false,\s*true,\s*\)",
                    dotAll: true,
                  ),
                ),
                matches(
                  RegExp(
                    r'Object\?\s+toJson\(.*?\)\s+=>\s+reflection.toJson\(',
                  ),
                ),
                matches(
                  RegExp(
                    r'Object\?\s+toJson\(\{bool duplicatedEntitiesAsID = false\}\)\s+=>\s+reflection.toJson\(null, null, duplicatedEntitiesAsID\)',
                  ),
                ),
                matches(
                  RegExp(
                    r'Map<String, dynamic>\?\s+toJsonMap\(\{bool duplicatedEntitiesAsID = false\}\)\s+=>\s+reflection.toJsonMap\(duplicatedEntitiesAsID: duplicatedEntitiesAsID\)',
                  ),
                ),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: [no part error]', tags: ['error'], () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          
          @EnableReflection()
          class Domain {
            final String name;
            final String suffix;
            
            Domain(this.name, this.suffix);
            
            bool equalsName(String name) => this.name == name;
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      var logs = <LogRecord>[];

      var res = await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        onLog: (msg) {
          _printToConsole(msg);
          logs.add(msg);
        },
      );

      expect(res.succeeded, isFalse);

      var logsSevere = logs.where((r) => r.level == Level.SEVERE).toList();

      expect(logsSevere, isNotEmpty);
      expect(logsSevere.join('\n'), contains('NO reflection part directive '));
    });

    test('EnableReflection[super class]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          mixin WithType {
            String get type ;
          }
          
          @EnableReflection()
          abstract class Op with WithType {
            @override
            final String type;
            
            Op(this.type);
            
            List<Set<int>> opMethod() => <Set<int>>[{1},{2}] ;
            
            List<Set<int?>> opMethodNullable() => <Set<int?>>[{1},{2,null}] ;
          }
          
          @EnableReflection()
          class OpA extends Op {
            int value;
            OpA(this.value) : super('a');
            
            Set<List<T>> opAMethod<T>() => <List<T>>{<T>[]};
          }
          
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf([
                contains('Op\$reflection'),
                contains('Op\$reflectionExtension'),
                contains('OpA\$reflection'),
                contains('OpA\$reflectionExtension'),
              ]),
              allOf(
                matches(
                  RegExp(
                    r'Object\?\s+toJson\(.*?\)\s+=>\s+reflection.toJson\(',
                  ),
                ),
                matches(
                  RegExp(
                    r'Map<String, dynamic>\?\s+toJsonMap\(.*?\)\s+=>\s+reflection.toJsonMap\(',
                  ),
                ),
              ),
              allOf(
                contains("case 'type':"),
                contains("case 'value':"),
                contains("_fieldsNames = const <String>['type', 'value']"),
                contains("_supperTypes = const <Type>[Op, WithType];"),
                matches(
                  RegExp(
                    r"__TR<List<Set<int>>>\(\s*List, <__TR>\[__TR.tSetInt\]\)",
                  ),
                ),
                matches(
                  RegExp(
                    r"__TR<List<Set<int\?>>>\(\s*List, <__TR>\[__TR.tSetInt\]\)",
                  ),
                ),
                matches(
                  RegExp(
                    r"__TR<Set<List>>\(\s*Set, <__TR>\[__TR.tListDynamic\]\)",
                  ),
                ),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    // In-process (covered) counterpart of the generic_fields fixture: the
    // field `TypeReflection` of a field inherited from a generic superclass.
    test('EnableReflection[generic super class fields]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          import 'other.dart' as o;
          import 'account_box.dart';

          part 'foo.reflection.g.dart';

          @EnableReflection()
          class Box<T> {
            T? value;
            List<T> items = [];
          }

          @EnableReflection()
          class IntBox extends Box<int> {}

          // Generic, fixing the superclass type argument: substituted too.
          @EnableReflection()
          class DoublePage<M> extends Box<double> {}

          // A `typedef` from a prefixed import: qualified (`o.Check`).
          @EnableReflection()
          class CheckBox extends Box<o.Check> {}

          // `Account` is given in `account_box.dart`, not imported here:
          // `dynamic`, and no `Account\$reflection()` dependency.
          @EnableReflection()
          class SpecialBox extends AccountBox {}

          class Late<T> {
            late T last;
          }

          // `last` is `String?`: nullable, as its `TypeReflection`.
          @EnableReflection()
          class NullableLate extends Late<String?> {}

          // A function type without `typedef`, and a record: their types
          // are checked to be nameable too.
          @EnableReflection()
          class FnBox extends Box<int Function(String)> {}

          @EnableReflection()
          class RecordBox extends Box<(int, {String s})> {}

        ''',
        '$_pkgName|lib/other.dart': '''
          typedef Check = bool Function(int);
        ''',
        '$_pkgName|lib/account.dart': '''
          class Account {
            String name = '';
          }
        ''',
        '$_pkgName|lib/account_box.dart': '''
          import 'account.dart';
          import 'foo.dart';

          class AccountBox extends Box<Account> {}
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf([
              contains('Box\$reflection'),
              contains('IntBox\$reflection'),
              // Through the generic `Box<T>`: `T` stays `dynamic`.
              contains('__TR.tDynamic'),
              contains('__TR.tListDynamic'),
              // Through `IntBox extends Box<int>`: substituted (since 2.14.1).
              contains('__TR.tInt'),
              contains('__TR.tListInt'),
              // Through the generic `DoublePage<M> extends Box<double>`.
              contains('__TR.tDouble'),
              // The prefixed `typedef`, qualified.
              contains('__TR<o.Check>(o.Check)'),
              isNot(contains('__TR<Check>(Check)')),
              // `Account` can't be named here: `dynamic` (`V` included).
              contains('FieldReflection<SpecialBox, dynamic>.direct('),
              contains('FieldReflection<FnBox, int Function(String)?>.direct('),
              contains(
                'FieldReflection<RecordBox, (int, {String s})?>.direct(',
              ),
              // A typed getter and setter per field (no casts):
              contains('(o) => o.value'),
              contains('(o, v) => o.value = v'),
              isNot(contains('Account?')),
              isNot(contains('__TR<Account>')),
              isNot(contains('Account\$reflection()')),
              // `late T last` as `String?`: `nullable` is `true`.
              matches(
                RegExp(
                  r"FieldReflection<NullableLate, String\?>\.direct\(\s*"
                  r"this,\s*Late,"
                  r"\s*__TR.tString,\s*'last',\s*true,",
                ),
              ),
            ]),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: records', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class User {
            
            String? email ;
            String pass ;
            
            User(this.email, {required this.pass});
            
            (bool,String?) checkPassword(String pass, {bool ignoreCase = false}) {
              var ok = ignoreCase ? this.pass.toLowerCase() == pass.toLowerCase() : this.pass == pass ;
              var error = ok ? null : 'Invalid password';
              return (ok,  error);
            }
            
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains(
                  "Version _version = Version.parse('${ReflectionFactory.VERSION}')",
                ),
              ),
              allOf(
                contains('User\$reflection'),
                contains('User\$reflectionExtension'),
              ),
              matches(
                RegExp(
                  r"'ignoreCase':\s*__PR\(\s*__TR.tBool\s*,\s*'ignoreCase'\s*,\s*false\s*,\s*false\s*,\s*false\s*\)",
                ),
              ),
              allOf(
                matches(RegExp(r"typedef __RCD1 = \(bool, String\?\);")),
                matches(
                  RegExp(r"MethodReflection<User,\s+\(bool, String\?\)>\("),
                ),
                matches(
                  RegExp(r"'checkPassword',\s+const __TR<__RCD1>\(__RCD1\),"),
                ),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: records+generics', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          class BaseA {}
          
          class Info<A,B> {
            final A a;
            final B b;
            
            Info(this.a, this.b);
          }
          
          @EnableReflection()
          class User<T extends BaseA> {
            
            String? email ;
            String pass ;
            
            User(this.email, {required this.pass});
            
            (T,Info<T,B>) base1(T a) {
              return (a, Info(a,b) );
            }
            
            T base2(T a) {
              return a;
            }
            
            (A,Info<A,B>) info<A extends BaseA,B>(A a, B b) {
              return (a, Info(a,b) );
            }
            
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains(
                  "Version _version = Version.parse('${ReflectionFactory.VERSION}')",
                ),
              ),
              allOf(
                contains('User\$reflection'),
                contains('User\$reflectionExtension'),
              ),
              allOf(
                matches(RegExp(r"typedef\s+__RCD1\s+=\s+\(dynamic,\s+Info\);")),
                matches(
                  RegExp(
                    r"case\s+'base1':\s+return\s+MethodReflection<User,\s+\(dynamic,\s+Info\)>\(",
                  ),
                ),
                matches(
                  RegExp(
                    r"case\s+'base2':\s+return\s+MethodReflection<User,\s+dynamic>\(",
                  ),
                ),
                matches(
                  RegExp(
                    r"case\s+'info':\s+return\s+MethodReflection<User,\s+\(dynamic,\s+Info\)>\(",
                  ),
                ),
                matches(RegExp(r"__TR<__RCD1>\(__RCD1\),")),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: records (named)', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class Validator {
          
            ({bool ok, String? error}) validate() => (ok: true, error: null);
          
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains(
                  "Version _version = Version.parse('${ReflectionFactory.VERSION}')",
                ),
              ),
              allOf(
                contains('Validator\$reflection'),
                contains('Validator\$reflectionExtension'),
                contains("typedef __RCD1 = ({String? error, bool ok});"),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test(
      'EnableReflection(reflectionClassName, reflectionExtensionName)',
      () async {
        var builder = ReflectionBuilder(verbose: true);

        var sourceAssets = {
          '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection(reflectionClassName: 'RefUser', reflectionExtensionName: 'RefUserExt')
          class User {
            static final double version = 1.0; 
            
            static bool isVersion(double ver) => version == ver;
            
            String? email ;
            String pass ;
            
            User(this.email, this.pass);
            
            String? get eMail => email;
            
            bool get hasEmail => email != null;
            
            bool checkPassword(String pass) {
              return this.pass == pass;
            }
          }
        
        ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        await testBuilder(
          builder,
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/foo.dart'},
          outputs: {
            '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains("part of 'foo.dart'"),
                contains('RefUser'),
                contains('RefUserExt'),
                matches(
                  RegExp(
                    r'Object\?\s+toJson\(.*?\)\s+=>\s+reflection.toJson\(',
                  ),
                ),
                matches(
                  RegExp(
                    r'Map<String, dynamic>\?\s+toJsonMap\(.*?\)\s+=>\s+reflection.toJsonMap\(',
                  ),
                ),
              ),
            ),
          },
          onLog: (msg) {
            _printToConsole(msg);
          },
          //packageConfig: packageConfig,
        );
      },
    );

    test('EnableReflection + source with part file', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo_extra.dart': '''

          part of 'foo.dart';

          @EnableReflection()
          class FooExtra extends Foo {
            int c ;

            FooExtra(super.a, super.b, this.c);
          }

        ''',
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          part 'foo_extra.dart';
          
          @EnableReflection()
          class Foo {
            int a ;
            int b ;
            Foo(this.a, this.b);
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart', '$_pkgName|lib/foo_extra.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
              contains("part of 'foo.dart'"),
              contains('Foo\$reflection'),
              contains('FooExtra\$reflection'),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection[optimizeReflectionInstances: true]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection(optimizeReflectionInstances: true)
          enum Status {a,b}
          
          @EnableReflection(optimizeReflectionInstances: true)
          class Foo {
            int n;
            Status s;
            Foo(this.n, {this.status = Status.a});
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf([
                contains('Status\$reflection'),
                contains('Status\$reflectionExtension'),
                contains('Foo\$reflection'),
                contains('Foo\$reflectionExtension'),
              ]),
              allOf([
                contains(
                  'final Expando<Status\$reflection> _objectReflections',
                ),
                contains('factory Status\$reflection([Status? object]) {'),
                contains('final Expando<Foo\$reflection> _objectReflections'),
                contains('factory Foo\$reflection([Foo? object]) {'),
              ]),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection[optimizeReflectionInstances: false]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection(optimizeReflectionInstances: false)
          enum Status {a,b}
          
          @EnableReflection(optimizeReflectionInstances: false)
          class Foo {
            int n;
            Status s;
            Foo(this.n, {this.status = Status.a});
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf([
                contains('Status\$reflection'),
                contains('Status\$reflectionExtension'),
                contains('Foo\$reflection'),
                contains('Foo\$reflectionExtension'),
              ]),
              isNot(
                anyOf([
                  contains(
                    'final Expando<Status\$reflection> _objectReflections',
                  ),
                  contains('factory Status\$reflection([Status? object]) {'),
                  contains('final Expando<Foo\$reflection> _objectReflections'),
                  contains('factory Foo\$reflection([Foo? object]) {'),
                  contains('// Dependency reflections:'),
                ]),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection + import [2 source files]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/status.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'status.reflection.g.dart';
          
          @EnableReflection()
          enum Status {a,b}
          
        ''',
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          
          import './status.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class Foo {
            int n;
            Status s;
            Foo(this.n, {this.status = Status.a});
          }
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/status.dart', '$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/status.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'status.dart'"),
              ),
              allOf([
                contains('Status\$reflection extends'),
                contains('Status\$reflectionExtension'),
                isNot(contains('Foo\$reflection extends')),
                isNot(contains('Foo\$reflectionExtension')),
              ]),
              allOf([
                contains(
                  'final Expando<Status\$reflection> _objectReflections',
                ),
                contains('factory Status\$reflection([Status? object]) {'),
              ]),
            ),
          ),
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf([
                isNot(contains('Status\$reflection extends')),
                isNot(contains('Status\$reflectionExtension')),
                contains('Foo\$reflection extends'),
                contains('Foo\$reflectionExtension'),
              ]),
              allOf([
                contains('final Expando<Foo\$reflection> _objectReflections'),
                contains('factory Foo\$reflection([Foo? object]) {'),
              ]),
              allOf([
                contains('Foo\$reflection()'),
                contains('// Dependency reflections:'),
                contains('Status\$reflection()'),
              ]),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection + generics + import [2 source files]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/status.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'status.reflection.g.dart';
          
          @EnableReflection()
          enum Status {a,b}
          
        ''',
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          
          import './status.dart';
        
          part 'foo.reflection.g.dart';
          
          class Wrapper<T> {
            final T o;
            
            Wrapper(this.o);
          }
          
          @EnableReflection()
          class Foo {
            int n;
            Wrapper<Status> s;
            Foo(this.n, {this.status = Status.a});
          }
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/status.dart', '$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/status.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'status.dart'"),
              ),
              allOf([
                contains('Status\$reflection extends'),
                contains('Status\$reflectionExtension'),
                isNot(contains('Foo\$reflection extends')),
                isNot(contains('Foo\$reflectionExtension')),
              ]),
              allOf([
                contains(
                  'final Expando<Status\$reflection> _objectReflections',
                ),
                contains('factory Status\$reflection([Status? object]) {'),
              ]),
            ),
          ),
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf([
                isNot(contains('Status\$reflection extends')),
                isNot(contains('Status\$reflectionExtension')),
                contains('Foo\$reflection extends'),
                contains('Foo\$reflectionExtension'),
              ]),
              allOf([
                contains('final Expando<Foo\$reflection> _objectReflections'),
                contains('factory Foo\$reflection([Foo? object]) {'),
              ]),
              allOf([
                contains('Foo\$reflection()'),
                contains('// Dependency reflections:'),
                contains('Status\$reflection()'),
              ]),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection + import + static [2 source files]', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/status.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'status.reflection.g.dart';
          
          @EnableReflection()
          enum Status {a,b}
          
        ''',
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          
          import './status.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class Foo {
            static Status? s;
            
            int n;
            
            Foo(this.n);
          }
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/status.dart', '$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/status.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'status.dart'"),
              ),
              allOf([
                contains('Status\$reflection extends'),
                contains('Status\$reflectionExtension'),
                isNot(contains('Foo\$reflection extends')),
                isNot(contains('Foo\$reflectionExtension')),
              ]),
              allOf([
                contains(
                  'final Expando<Status\$reflection> _objectReflections',
                ),
                contains('factory Status\$reflection([Status? object]) {'),
              ]),
            ),
          ),
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf([
                isNot(contains('Status\$reflection extends')),
                isNot(contains('Status\$reflectionExtension')),
                contains('Foo\$reflection extends'),
                contains('Foo\$reflectionExtension'),
              ]),
              allOf([
                contains('final Expando<Foo\$reflection> _objectReflections'),
                contains('factory Foo\$reflection([Foo? object]) {'),
              ]),
              allOf([
                contains('Foo\$reflection()'),
                contains('// Dependency reflections:'),
                contains('Status\$reflection()'),
              ]),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test(
      'EnableReflection + import + type recursion [2 source files]',
      () async {
        var builder = ReflectionBuilder(verbose: true);

        var sourceAssets = {
          '$_pkgName|lib/status.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'status.reflection.g.dart';
          
          @EnableReflection()
          enum Status {a,b}
          
          @EnableReflection()
          class Wrapper1<T> {
            final T o ;
            final Wrapper2<T> w ;
            
            Wrapper1(this.o, this.w);
          }
          
          @EnableReflection()
          class Wrapper2<T> {
            final T o ;
            final Wrapper1<T> w ;
            
            Wrapper2(this.o,this.w);
          }
          
        ''',
          '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
          
          import './status.dart';
        
          part 'foo.reflection.g.dart';
          
          @EnableReflection()
          class Foo {
            int n;
            Status s;
            Wrapper1<T>? w ;
            
            Foo(this.n, {this.status = Status.a, this.w});
          }
        ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        await testBuilder(
          builder,
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/status.dart', '$_pkgName|lib/foo.dart'},
          outputs: {
            '$_pkgName|lib/status.reflection.g.dart': decodedMatches(
              allOf(
                allOf(
                  contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                  contains(
                    'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                  ),
                  contains("part of 'status.dart'"),
                ),
                allOf([
                  contains('Status\$reflection extends'),
                  contains('Status\$reflectionExtension'),
                  isNot(contains('Foo\$reflection extends')),
                  isNot(contains('Foo\$reflectionExtension')),
                ]),
                allOf([
                  contains(
                    'final Expando<Status\$reflection> _objectReflections',
                  ),
                  contains('factory Status\$reflection([Status? object]) {'),
                ]),
              ),
            ),
            '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
              allOf(
                allOf(
                  contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                  contains(
                    'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                  ),
                  contains("part of 'foo.dart'"),
                ),
                allOf([
                  isNot(contains('Status\$reflection extends')),
                  isNot(contains('Status\$reflectionExtension')),
                  contains('Foo\$reflection extends'),
                  contains('Foo\$reflectionExtension'),
                ]),
                allOf([
                  contains('final Expando<Foo\$reflection> _objectReflections'),
                  contains('factory Foo\$reflection([Foo? object]) {'),
                ]),
                allOf([
                  contains('Foo\$reflection()'),
                  contains('// Dependency reflections:'),
                  contains('Status\$reflection()'),
                ]),
              ),
            ),
          },
          onLog: (msg) {
            _printToConsole(msg);
          },
        );
      },
    );

    test(
      'EnableReflection + enum with a static const of its own type',
      () async {
        // Regression: `_valuesByName` was built from every `static const` field
        // of the enum's own type, so an alias like `static const Color def =
        // Color.red;` was emitted as if it were a real enum value. Because the
        // map is sorted and `EnumReflection.getName` returns the first matching
        // entry, `def` shadowed `red` and `Color.red` serialized as `"def"`.
        var builder = ReflectionBuilder(verbose: true);

        var sourceAssets = {
          '$_pkgName|lib/color.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'color.reflection.g.dart';

          @EnableReflection()
          enum Color {
            red,
            green,
            blue;

            static const Color def = Color.red;

            static final Color fallback = Color.blue;
          }

        ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        await testBuilder(
          builder,
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/color.dart'},
          outputs: {
            '$_pkgName|lib/color.reflection.g.dart': decodedMatches(
              allOf(
                contains('Color\$reflection extends EnumReflection<Color>'),
                // Only the real enum constants:
                contains("'blue': Color.blue"),
                contains("'green': Color.green"),
                contains("'red': Color.red"),
                // The `static const`/`static final` aliases must NOT be values:
                isNot(contains("'def': Color.def")),
                isNot(contains("'fallback': Color.fallback")),
              ),
            ),
          },
          onLog: (msg) {
            _printToConsole(msg);
          },
        );
      },
    );

    test('EnableReflection + advanced enum', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/status.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'status.reflection.g.dart';
          
          @EnableReflection()
          enum Status {
            a(10),
            b(20);
            
            static final defaultStatus = Status.a;
            
            final int id;
            
            const Status(this.id);
            
            bool get isFoo => true;
            
            int calc(int m) => 10 * m;
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/status.dart'},
        outputs: {
          '$_pkgName|lib/status.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'status.dart'"),
              ),
              allOf([
                contains('Status\$reflection extends EnumReflection<Status>'),
                contains('Status\$reflectionExtension'),
                isNot(contains('Foo\$reflection extends')),
                isNot(contains('Foo\$reflectionExtension')),
              ]),
              allOf([
                contains(
                  'final Expando<Status\$reflection> _objectReflections',
                ),
                contains('factory Status\$reflection([Status? object]) {'),
                contains(
                  ' _valuesByName = const <String, Status>{\n'
                  '    \'a\': Status.a,\n'
                  '    \'b\': Status.b,\n'
                  '  };\n',
                ),
                contains('_fieldsNames = const <String>[\'id\', \'isFoo\'];'),
              ]),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('ReflectionBridge', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ReflectionBridge([User])
          class UserReflection {}
          
          class User {
            String? email ;
            String pass ;
            
            User(this.email, this.pass);
            
            bool get hasEmail => email != null;
            
            bool checkPassword(String pass) {
              return this.pass == pass;
            }
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
              contains("part of 'foo.dart'"),
              contains('User\$reflection'),
              contains('User\$reflectionExtension'),
              contains('UserReflection\$reflectionExtension'),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
        //packageConfig: packageConfig,
      );
    });

    test('ReflectionBridge(reflectionBridgeExtensionName)', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ReflectionBridge(
            [User],
            bridgeExtensionName: 'BridgeExt',
            reflectionClassNames: {User: 'UserRef'},
            reflectionExtensionNames: {User: 'UserRefExt'},
          )
          class UserReflection {}
          
          class User {
            String? email ;
            String pass ;
            
            User(this.email, this.pass);
            
            bool get hasEmail => email != null;
            
            bool checkPassword(String pass) {
              return this.pass == pass;
            }
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
              contains("part of 'foo.dart'"),
              contains('UserRef'),
              contains('UserRefExt'),
              contains('BridgeExt'),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    void testClassProxyLibraryPath(bool sequential) async {
      var builder = reflectionFactory(
        BuilderOptions({
          'verbose': true,
          'sequential': sequential,
          'timeout': '45 sec',
        }),
      );

      expect(builder.verbose, isTrue);
      expect(builder.sequential, equals(sequential));
      expect(builder.buildStepTimeout, equals(Duration(seconds: 45)));

      expect(
        builder.toString(verbose: true),
        allOf(
          contains('verbose: true'),
          contains('sequential: $sequential'),
          contains('buildStepTimeout: 45 sec'),
        ),
      );

      var sourceAssets = {
        '$_pkgName|lib/simple_api.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'reflection/simple_api.g.dart';
          
          @EnableReflection()
          class SimpleAPI {
            final String name;
            
            SimpleAPI(this.name);
            
            void nothing() {}
            
            @IgnoreClassProxyMethod()
            void ignore1() {}
            
            int compute() => 1;
            
            int computeSum(int a, int? b) => a + (b ?? 0) ;
            
            Future<int?>? computeMultiply(int a, int b) async => a * b ;
            
            FutureOr<int?>? computeDivide(int a, int b, Future future) => a / b ;
            
            int computeSum3(int a, {int? b, int? c}) => a + (b ?? 0) + (c ?? 0) ;
            
            R computeFunction<R>( R Function() callback ) => callback();
            
            Future<R> computeFunctionAsync<R>( FutureOr<R> Function() callback ) => callback(); 
            
            @override
            String toString() => 'SimpleAPI{ name: \$name }';
          }
        ''',
        '$_pkgName|lib/extra_api.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'reflection/extra_api.g.dart';
          
          @EnableReflection()
          class ExtraAPI {
            final String name;
            
            ExtraAPI(this.name);
            
            void nothing2() {}
          }
        ''',
        '$_pkgName|lib/nothing_api.dart': '''
        
          class NothingAPI {
            final String name;
            
            NothingAPI(this.name);
            
            void nothing2() {}
          }
        ''',
        '$_pkgName|lib/foo.dart':
            '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ClassProxy('SimpleAPI', libraryPath: 'package:$_pkgName/simple_api.dart')
          class SimpleAPIProxy implements ClassProxyListener {
          }
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {
          '$_pkgName|lib/simple_api.dart',
          '$_pkgName|lib/foo.dart',
          '$_pkgName|lib/extra_api.dart',
        },
        outputs: {
          '$_pkgName|lib/reflection/simple_api.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of '../simple_api.dart'"),
                contains('SimpleAPI\$reflection'),
              ),
            ),
          ),
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains('SimpleAPIProxy\$reflectionProxy'),
              ),
              allOf(
                contains('void nothing() {'),
                isNot(contains('void ignore1() {')),
                contains('int compute() {'),
                contains('int computeSum(int a, int? b) {'),
                contains('Future<int?>? computeMultiply(int a, int b) {'),
                contains(
                  'FutureOr<int?>? computeDivide(int a, int b, Future<dynamic> future) {',
                ),
              ),
              allOf(
                contains('int computeSum3(int a, {int? b, int? c}) {'),
                contains(
                  'Future<R> computeFunctionAsync<R>(FutureOr<R> Function() callback) {',
                ),
                matches(
                  RegExp(
                    "onCall(\\s*this,\\s*'computeSum3',\\s*<String, dynamic>{\n'a': a,\n'b': b,\n'c': c,\n},"
                        .replaceAll('\n', r'\s+')
                        .replaceAll('(', r'\(')
                        .replaceAll(')', r'\)'),
                  ),
                ),
              ),
            ),
          ),
          '$_pkgName|lib/reflection/extra_api.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of '../extra_api.dart'"),
                contains('ExtraAPI\$reflection'),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    }

    test(
      'ClassProxy: SimpleAPI (through libraryPath) +sequential',
      () => testClassProxyLibraryPath(true),
    );

    test(
      'ClassProxy: SimpleAPI (through libraryPath) -sequential',
      () => testClassProxyLibraryPath(false),
    );

    test('EnableReflection: import-qualified type names', () async {
      // Regression: type names were emitted unqualified, so a type reachable
      // only through a prefixed import produced a generated part that
      // referenced an undefined name.
      //
      // Covers every way a type can be reached from the input library, since
      // the rule is "qualify only what needs it": over-qualifying is just as
      // broken as under-qualifying.
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/plain.dart': '''

          class PlainA {
            int a;
            PlainA(this.a);
          }

          class PlainB {
            int b;
            PlainB(this.b);
          }

        ''',
        '$_pkgName|lib/shown.dart': '''

          class ShownOnly {
            int s;
            ShownOnly(this.s);
          }

          class NotShown {
            int n;
            NotShown(this.n);
          }

        ''',
        '$_pkgName|lib/deep.dart': '''

          class Deep {
            int d;
            Deep(this.d);
          }

        ''',
        '$_pkgName|lib/facade.dart': '''

          export 'deep.dart';

          class Facade {
            int f;
            Facade(this.f);
          }

        ''',
        '$_pkgName|lib/other.dart': '''

          class Other {
            int v;
            Other(this.v);
          }

          class Hidden {
            int h;
            Hidden(this.h);
          }

          enum Flavor { sweet, salty }

        ''',
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';
          import 'package:mime/mime.dart' as mime;

          import 'plain.dart';
          import 'shown.dart' show ShownOnly;
          import 'facade.dart' as f;
          import 'other.dart' as o;
          import 'other.dart' hide Other, Flavor;

          part 'foo.reflection.g.dart';

          class Local {
            int l;
            Local(this.l);
          }

          @EnableReflection()
          class Holder<T extends o.Other> {
            int count;
            String label;
            PlainA? plainA;
            PlainB? plainB;
            ShownOnly? shown;
            Local? local;
            Hidden? hidden;

            o.Other? other;
            o.Flavor? flavor;
            f.Deep? deep;
            f.Facade? facade;
            mime.MimeTypeResolver? resolver;

            List<o.Other>? many;
            Map<String, o.Other>? byName;
            Map<PlainA, List<f.Deep>>? nested;
            T? bounded;

            Holder(this.count, this.label);

            o.Other? echo(o.Other? v, PlainA? p) => v;
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf([
              // --- must be qualified ---
              // Reached only through the `o` prefix (the unprefixed import of
              // the same library hides `Other` and `Flavor`).
              contains('__TR<o.Other>(o.Other)'),
              contains('o.Flavor'),
              // Declared in a library imported with a prefix.
              contains('__TR<f.Facade>(f.Facade)'),
              // Re-exported by the prefixed library, so it is NOT declared in
              // the library named by the import directive.
              contains('__TR<f.Deep>(f.Deep)'),
              // A prefixed `package:` import.
              contains('mime.MimeTypeResolver'),
              // Nested inside type arguments, not just at the top level.
              contains('__TR<List<o.Other>>'),
              contains('Map<String, o.Other>'),
              contains('Map<PlainA, List<f.Deep>>'),

              // --- must NOT be qualified ---
              // Normal unprefixed import.
              contains('__TR<PlainA>(PlainA)'),
              contains('__TR<PlainB>(PlainB)'),
              // Unprefixed import with `show`.
              contains('__TR<ShownOnly>(ShownOnly)'),
              // Declared in the library being generated for.
              contains('__TR<Local>(Local)'),
              // Visible through the unprefixed import that hides only `Other`.
              contains('__TR<Hidden>(Hidden)'),

              // Nothing reachable unprefixed may pick up a prefix, and
              // `dart:core` is never qualified.
              isNot(contains('o.PlainA')),
              isNot(contains('o.Hidden')),
              isNot(contains('f.PlainA')),
              isNot(contains('o.int')),
              isNot(contains('o.String')),
              isNot(contains('mime.int')),
            ]),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    group('ClassProxy: forwardAnnotations', () {
      /// Builds a proxy of a `Vault` class with [methods], using
      /// [forwardAnnotations]. Returns the errors logged by the builder.
      Future<List<String>> buildVaultProxy(
        String methods, {
        required String forwardAnnotations,
        Map<String, Object> outputs = const {},
      }) async {
        var sourceAssets = {
          '$_pkgName|lib/other.dart': '''
          class Secret { const Secret(); }
          ''',
          '$_pkgName|lib/foo.dart':
              '''
          import 'package:reflection_factory/reflection_factory.dart';
          import 'other.dart' as other;

          part 'foo.reflection.g.dart';

          class Secret { const Secret(); }

          class Tag\$ { const Tag\$(); }

          extension type const Code(String s) {}

          const code = Code('x');

          class Vault {
            $methods
          }

          @ClassProxy('Vault', forwardAnnotations: $forwardAnnotations)
          class VaultProxy implements ClassProxyListener {
          }
          ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        var errors = <String>[];

        await testBuilder(
          ReflectionBuilder(verbose: true),
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/foo.dart'},
          outputs: outputs,
          onLog: (msg) {
            if (msg.level >= Level.SEVERE) {
              errors.add('${msg.message} ${msg.error}');
            }
          },
        );

        return errors;
      }

      test('annotated method and parameters', () async {
        var errors = await buildVaultProxy(
          '''
            @Secret()
            void lock(@Tag\$() String name\$, @other.Secret() int kind) {}

            void count(@other.Secret() int kind, @Code('x') int unit) {}
          ''',
          forwardAnnotations: '{Secret, Tag\$}',
          outputs: {
            '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
              allOf(
                contains('const ClassProxyMethodInfo('),
                contains("annotations: <String>{'Secret'}"),
                contains(r"'name\$': <String>{'Tag\$'}"),
                // From another library, or not configured:
                isNot(contains("'kind': <String>")),
                isNot(contains("'unit': <String>")),
              ),
            ),
          },
        );

        expect(errors, isEmpty);
      });

      test('error: extension type', () async {
        for (var annotation in ["@Code('x')", '@code']) {
          var errors = await buildVaultProxy(
            'void open($annotation String code) {}',
            forwardAnnotations: '{Code}',
          );

          expect(errors.join('\n'), contains('is an extension type'));
        }
      });

      test('error: types with the same name', () async {
        var errors = await buildVaultProxy(
          'void open(@Secret() String code) {}',
          forwardAnnotations: '{Secret, other.Secret}',
        );

        expect(errors.join('\n'), contains('Types with the same name'));
      });
    });

    test(
      'ClassProxy: ignoreParametersTypes drops the first parameter',
      () async {
        // Regression: `_writeParameters` wrote its separator based on the
        // unfiltered loop index, so dropping parameter 0 left the comma on the
        // next one -- `int compute(, int a)` -- and the build failed to parse.
        // The pre-existing test only ignored a trailing parameter.
        var builder = ReflectionBuilder(verbose: true);

        var sourceAssets = {
          '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'foo.reflection.g.dart';

          @ClassProxy('FilterAPI', ignoreParametersTypes: {Future})
          class FilterAPIProxy implements ClassProxyListener {
          }

          @EnableReflection()
          class FilterAPI {
            int computeFirst(Future f, int a) => a;

            int computeMiddle(int a, Future f, int b) => a;

            int computeLast(int a, Future f) => a;
          }

        ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        await testBuilder(
          builder,
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/foo.dart'},
          outputs: {
            '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
              allOf(
                contains('int computeFirst(int a)'),
                contains('int computeMiddle(int a, int b)'),
                contains('int computeLast(int a)'),
                isNot(contains('(, ')),
              ),
            ),
          },
          onLog: (msg) {
            _printToConsole(msg);
          },
        );
      },
    );

    test('EnableReflection: record types', () async {
      // Regression: `recordDeclaration` emitted no comma between the
      // positional fields and the named group -- `(double{bool y})` -- and no
      // trailing comma for a single positional field -- `(int)` -- both of
      // which are parse errors that aborted the build.
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'foo.reflection.g.dart';

          @EnableReflection()
          class Rec {
            (int,) one;

            (double x, {bool y}) mixed;

            (int, String) plain;

            ({int a, int b}) namedOnly;

            Rec(this.one, this.mixed, this.plain, this.namedOnly);
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              // Single positional field: mandatory trailing comma.
              contains('= (int,);'),
              // Positional + named: separated by a comma.
              contains('= (double, {bool y});'),
              // Unaffected shapes:
              contains('= (int, String);'),
              contains('= ({int a, int b});'),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('ClassProxy: method with multiple type parameters', () async {
      // Regression: `typeParametersSignature` wrote each type parameter with
      // no separator, so `pair<A, B>` was generated as `pair<AB>`. That is
      // still valid Dart, so `dart_style` accepted it and the file was
      // written -- the breakage only surfaced later as "Undefined class 'A'".
      // The pre-existing tests only used a single type parameter.
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'foo.reflection.g.dart';

          @ClassProxy('MultiAPI')
          class MultiAPIProxy implements ClassProxyListener {
          }

          @EnableReflection()
          class MultiAPI {
            A pair<A, B>(A a, B b) => a;

            C triple<A, B, C>(A a, B b, C c) => c;

            R single<R>(R r) => r;
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              contains('A pair<A, B>(A a, B b)'),
              contains('C triple<A, B, C>(A a, B b, C c)'),
              // A single type parameter was already correct:
              contains('R single<R>(R r)'),
              isNot(contains('pair<AB>')),
              isNot(contains('triple<ABC>')),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: operator >>>', () async {
      // Regression: `>>>` (Dart 2.14) was missing from the operator blocklist
      // in `isValidMethodName`, so the generator emitted `o!.>>>` and the
      // whole build failed with "Expected an identifier".
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'foo.reflection.g.dart';

          @EnableReflection()
          class Vec {
            final int x;

            Vec(this.x);

            Vec operator >>>(int n) => Vec(x >>> n);

            Vec operator >>(int n) => Vec(x >> n);

            int get value => x;
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              contains('Vec\$reflection extends __ClassReflectionBase<Vec>'),
              // Operators are not reflected as methods:
              isNot(contains("'>>>'")),
              isNot(contains("'>>'")),
              // Regular members still are:
              contains("'value'"),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('EnableReflection: alias name collision', () async {
      // Regression: `_buildAliasName` never incremented its counter, so a
      // library declaring names colliding with both the base alias and its
      // `0` suffix hung the builder in an infinite loop.
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'foo.reflection.g.dart';

          class __TR {}
          class __TR0 {}
          class __TI {}
          class __TI0 {}
          class __ClassReflectionBase {}

          @EnableReflection()
          class Simple {
            final int x;

            Simple(this.x);
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              // The class reflections' base class, past its taken name:
              contains(
                'Simple\$reflection extends __ClassReflectionBase0<Simple>',
              ),
              // The alias skipped past both taken names:
              contains('__TR1'),
              contains('__TI1'),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    }, timeout: Timeout(Duration(seconds: 60)));

    test('ClassProxy: SimpleAPI', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ClassProxy('SimpleAPI', ignoreParametersTypes: {Future})
          class SimpleAPIProxy implements ClassProxyListener {
          }
          
          @EnableReflection()
          class SimpleAPI {
            final String name;
            
            SimpleAPI(this.name);
            
            void nothing() {}
            
            int compute() => 1;
            
            int computeSum(int a, int? b) => a + (b ?? 0) ;
            
            Future<int?>? computeMultiply(int a, int b) async => a * b ;
            
            FutureOr<int?>? computeDivide(int a, int b, Future future) => a / b ;
            
            int computeSum3(int a, {int? b, int? c}) => a + (b ?? 0) + (c ?? 0) ;
            
            R computeFunction<R>( R Function() callback ) => callback();
            
            Future<R> computeFunctionAsync<R>( FutureOr<R> Function() callback ) => callback(); 
            
            @override
            String toString() => 'SimpleAPI{ name: \$name }';
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
                contains('SimpleAPIProxy\$reflectionProxy'),
              ),
              allOf(
                contains('void nothing() {'),
                contains('int compute() {'),
                contains('int computeSum(int a, int? b) {'),
                contains('Future<int?>? computeMultiply(int a, int b) {'),
                contains('FutureOr<int?>? computeDivide(int a, int b) {'),
              ),
              allOf(
                contains('int computeSum3(int a, {int? b, int? c}) {'),
                contains(
                  'Future<R> computeFunctionAsync<R>(FutureOr<R> Function() callback) {',
                ),
                matches(
                  RegExp(
                    "onCall(\\s*this,\\s*'computeSum3',\\s*<String, dynamic>{\n'a': a,\n'b': b,\n'c': c,\n},"
                        .replaceAll('\n', r'\s+')
                        .replaceAll('(', r'\(')
                        .replaceAll(')', r'\)'),
                  ),
                ),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('ClassProxy: SimpleAPI (alwaysReturnFuture)', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ClassProxy('SimpleAPI', alwaysReturnFuture: true)
          class SimpleAPIProxy implements ClassProxyListener {
          }
          
          class SimpleAPI {
            final String name;
            
            SimpleAPI(this.name);
            
            void nothing() {}
            
            int compute() => 1;
            
            int computeSum(int a, int b) => a + b ;
            
            Future<int?>? computeMultiply(int a, int b) async => a * b ;
            
            FutureOr<int?> computeDivide(int a, int b) => a / b ;
            
            @override
            String toString() => 'SimpleAPI{ name: \$name }';
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf(
                contains('SimpleAPIProxy\$reflectionProxy'),
                contains('Future<void> nothing() {'),
                contains('Future<int> compute() {'),
                contains('Future<int> computeSum(int a, int b) {'),
                contains('Future<int?>? computeMultiply(int a, int b) {'),
                contains('Future<int?> computeDivide(int a, int b) {'),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test('ClassProxy: SimpleAPI (traverseReturnTypes)', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ClassProxy('SimpleAPI', traverseReturnTypes: {Wrapper})
          class SimpleAPIProxy implements ClassProxyListener {
          }
          
          class SimpleAPI {
            final String name;
            
            SimpleAPI(this.name);
            
            void nothing() {}
            
            Wrapper<int> compute() => 1;
            
            int computeSum(int a, int b) => a + b ;
            
            Future<Wrapper<int>>? computeMultiply(int a, int b) async => a * b ;
            
            @override
            String toString() => 'SimpleAPI{ name: \$name }';
          }
          
          class Wrapper<T> {
            final T value ;
            Wrapper(this.value);
          }
        
        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              allOf(
                contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                contains(
                  'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                ),
                contains("part of 'foo.dart'"),
              ),
              allOf(
                contains('SimpleAPIProxy\$reflectionProxy'),
                contains('void nothing() {'),
                contains('int compute() {'),
                contains('int computeSum(int a, int b) {'),
                contains('Future<int> computeMultiply(int a, int b) {'),
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });

    test(
      'ClassProxy: SimpleAPI (alwaysReturnFuture+traverseReturnTypes)',
      () async {
        var builder = ReflectionBuilder(verbose: true);

        var sourceAssets = {
          '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';
          
          @ClassProxy('SimpleAPI', alwaysReturnFuture: true, traverseReturnTypes: {Wrapper})
          class SimpleAPIProxy implements ClassProxyListener {
          }
          
          class SimpleAPI {
            final String name;
            
            SimpleAPI(this.name);
            
            void nothing() {}
            
            Wrapper<int> compute() => 1;
            
            int computeSum(int a, int b) => a + b ;
            
            Future<Wrapper<int>>? computeMultiply(int a, int b) async => a * b ;
            
            @override
            String toString() => 'SimpleAPI{ name: \$name }';
          }
          
          class Wrapper<T> {
            final T value ;
            Wrapper(this.value);
          }
        
        ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        await testBuilder(
          builder,
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/foo.dart'},
          outputs: {
            '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
              allOf(
                allOf(
                  contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                  contains(
                    'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                  ),
                  contains("part of 'foo.dart'"),
                ),
                allOf(
                  contains('SimpleAPIProxy\$reflectionProxy'),
                  contains('Future<void> nothing() {'),
                  contains('Future<int> compute() {'),
                  contains('Future<int> computeSum(int a, int b) {'),
                  contains('Future<int> computeMultiply(int a, int b) {'),
                ),
              ),
            ),
          },
          onLog: (msg) {
            _printToConsole(msg);
          },
        );
      },
    );

    test(
      'ClassProxy: MimeTypeResolverProxy (libraryPath: package:mime/mime.dart)',
      () async {
        var builder = ReflectionBuilder(verbose: true);

        var sourceAssets = {
          '$_pkgName|lib/foo.dart': '''
        
          import 'package:reflection_factory/reflection_factory.dart';
        
          part 'foo.reflection.g.dart';

          @ClassProxy('MimeTypeResolver', libraryPath: 'package:mime/mime.dart')
          class MimeTypeResolverProxy implements ClassProxyListener {
          }
          
        ''',
        };

        final readerWriter = TestReaderWriter(rootPackage: _pkgName);
        await readerWriter.testing.loadIsolateSources();

        await testBuilder(
          builder,
          sourceAssets,
          readerWriter: readerWriter,
          generateFor: {'$_pkgName|lib/foo.dart'},
          outputs: {
            '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
              allOf(
                allOf(
                  contains('GENERATED CODE - DO NOT MODIFY BY HAND'),
                  contains(
                    'BUILDER: reflection_factory/${ReflectionFactory.VERSION}',
                  ),
                  contains("part of 'foo.dart'"),
                ),
                allOf(
                  contains('MimeTypeResolverProxy\$reflectionProxy'),
                  contains(
                    'String? lookup(String path, {List<int>? headerBytes}) {',
                  ),
                  contains(
                    'void addExtension(String extension, String mimeType) {',
                  ),
                ),
              ),
            ),
          },
          onLog: (msg) {
            _printToConsole(msg);
          },
        );
      },
    );

    // Many `ClassProxy`s in one library share the index of the resolver's
    // classes: the second one, with a `libraryPath`, resolves libraries that
    // weren't indexed by the first one.
    test('ClassProxy: many proxies in one library', () async {
      var builder = ReflectionBuilder(verbose: true);

      var sourceAssets = {
        '$_pkgName|lib/foo.dart': '''

          import 'package:reflection_factory/reflection_factory.dart';

          part 'foo.reflection.g.dart';

          @ClassProxy('LocalAPI')
          class LocalAPIProxy implements ClassProxyListener {
          }

          @ClassProxy('MimeTypeResolver', libraryPath: 'package:mime/mime.dart')
          class MimeTypeResolverProxy implements ClassProxyListener {
          }

          class LocalAPI {
            int compute(int a) => a;
          }

        ''',
      };

      final readerWriter = TestReaderWriter(rootPackage: _pkgName);
      await readerWriter.testing.loadIsolateSources();

      await testBuilder(
        builder,
        sourceAssets,
        readerWriter: readerWriter,
        generateFor: {'$_pkgName|lib/foo.dart'},
        outputs: {
          '$_pkgName|lib/foo.reflection.g.dart': decodedMatches(
            allOf(
              contains('LocalAPIProxy\$reflectionProxy'),
              contains('int compute(int a) {'),
              contains('MimeTypeResolverProxy\$reflectionProxy'),
              contains(
                'String? lookup(String path, {List<int>? headerBytes}) {',
              ),
            ),
          ),
        },
        onLog: (msg) {
          _printToConsole(msg);
        },
      );
    });
  });
}

int _pkgCacheCount = 1;

// Ensure every test gets its own unique package name
String get _pkgName => 'pkg$_pkgCacheCount';
