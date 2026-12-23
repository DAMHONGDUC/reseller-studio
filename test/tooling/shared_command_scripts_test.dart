import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const String scripts = 'packages/script-tools/flutter';

  test('every command is a make target from the shared script-tools', () {
    final String makefile = File('Makefile').readAsStringSync();
    final Directory localTool = Directory('tool');
    final Iterable<FileSystemEntity> localScripts = localTool.existsSync()
        ? localTool.listSync().where(
            (FileSystemEntity file) =>
                file is File && file.path.endsWith('.sh'),
          )
        : const <FileSystemEntity>[];

    expect(makefile, contains('SCRIPT_TOOLS := packages/script-tools'));
    expect(makefile, contains(r'include $(SCRIPT_TOOLS)/common/commands.mk'));
    expect(File('$scripts/commands.conf').existsSync(), isTrue);
    expect(File('melos.yaml').existsSync(), isFalse);
    expect(localScripts, isEmpty);
  });

  test('every deploy and release installs config first', () {
    // Owner's rule: env, deploy-be and release-* are three parts, and the
    // first runs inside the other two before anything is built or sent.
    const String config = 'install_flavor_config "\$TARGET"';
    final String common = File('$scripts/lib/common.sh').readAsStringSync();
    final Map<String, String> after = <String, String>{
      'deploy_backend.sh': 'bash "\$FLUTTER_TOOLS_DIR/deploy_firebase.sh"',
      'release_ios.sh': 'bundle exec fastlane beta',
      'release_android.sh': 'build_flutter_android "\$',
    };

    expect(common, contains('bash "\$FLUTTER_TOOLS_DIR/prepare_env.sh"'));

    for (final MapEntry<String, String> entry in after.entries) {
      final String script = File('$scripts/${entry.key}').readAsStringSync();

      expect(
        script.indexOf(config),
        greaterThanOrEqualTo(0),
        reason: entry.key,
      );
      expect(
        // The last call: an earlier one may only check that it can run.
        script.lastIndexOf(entry.value),
        greaterThan(script.indexOf(config)),
        reason: entry.key,
      );
    }
  });

  test('a release never deploys the backend and never sets up', () {
    final String release = File('$scripts/release_ios.sh').readAsStringSync();

    // The backend is its own command, deploy-be-* — owner's rule.
    // A call, not a mention: its own comment names deploy_backend.sh.
    expect(release, isNot(contains('bash "\$FLUTTER_TOOLS_DIR/deploy_')));
    // A release builds the tree as it stands. A tree that needs restoring is
    // restored by `make setup` first, on purpose.
    expect(release, isNot(contains('bash "\$FLUTTER_TOOLS_DIR/set_up.sh"')));
  });

  test('the preflight gate is a shared fastlane lane make calls', () {
    final String makefile = File('Makefile').readAsStringSync();
    final String app = File('ios/fastlane/Fastfile').readAsStringSync();
    final String shared = File('$scripts/fastlane/Fastfile').readAsStringSync();

    expect(makefile, contains('bundle exec fastlane preflight'));
    expect(shared, contains('lane :preflight'));

    // A lane copied here is one that stops getting the next fix — the app
    // Fastfile imports the pipeline and declares only what it is aiming at.
    expect(app, contains('import "../../$scripts/fastlane/Fastfile"'));
    expect(app, isNot(contains('lane :')));
  });

  test('beta names an export plist only when it wrote one', () {
    final String fastfile = File('$scripts/fastlane/Fastfile')
        .readAsStringSync();

    // An empty `--export-options-plist=` counts as given to build_ipa.sh, so
    // it drops its own `--export-method` and the export dies on a path of "".
    expect(
      fastfile,
      contains(
        'command << "--export-options-plist=#{export_plist}" if export_plist',
      ),
    );
    expect(fastfile, isNot(contains('export_flag')));
  });

  test('firebase deploy checks project access before it sends anything', () {
    final String deploy = File('$scripts/deploy_firebase.sh')
        .readAsStringSync();
    final int accessCheck = deploy.indexOf('projects:list --json');
    final int firstDeploy = deploy.indexOf(r'"$FIREBASE" deploy');

    // The 403 this replaces names neither the account nor the project, and the
    // CLI keeps one login for every repo on the machine.
    expect(deploy, contains('login:list'));
    expect(accessCheck, greaterThanOrEqualTo(0));
    expect(firstDeploy, greaterThan(accessCheck));

    // CI signs in as a service account that often cannot enumerate projects at
    // all — a list that fails is skipped, never read as a missing project.
    expect(deploy, contains('access was not checked'));
  });

  test('the archive resolves swift packages before flutter builds', () {
    final String build = File('$scripts/build_ipa.sh').readAsStringSync();
    final int resolve = build.indexOf('-resolvePackageDependencies');
    final int buildIpa = build.indexOf(r'$FL build ipa');

    // flutter runs its own resolve without -skipPackageUpdates and drops that
    // step's stdout, so an unreachable github dies with the reason cut off.
    expect(resolve, greaterThanOrEqualTo(0));
    expect(buildIpa, greaterThan(resolve));

    // Warming any other directory would leave flutter's resolve fetching anyway.
    expect(build, contains('-clonedSourcePackagesDirPath'));

    // The probe this replaced answered a different question: an HTTP GET to
    // github.com succeeded while the git fetch behind SPM timed out on 443.
    expect(build, isNot(contains('curl')));
  });

  test('nothing reaches fastlane without a UTF-8 locale', () {
    final String makefile = File('Makefile').readAsStringSync();
    // Shared by every platform's scripts, so it lives in common/lib.
    final String ruby = File('packages/script-tools/common/lib/ruby.sh')
        .readAsStringSync();
    final String common = File('$scripts/lib/common.sh').readAsStringSync();
    final int guard = makefile.indexOf('LANG=en_US.UTF-8');
    final int lane = makefile.indexOf('bundle exec fastlane preflight');

    // Ruby fixes `Encoding.default_external` at startup, and fastlane reads
    // the shared Fastfile with it — so under `LANG=C` the lane dies on the
    // first em dash, with syntax errors naming lines that are fine.
    expect(ruby, contains('ensure_utf8_locale()'));
    expect(common, contains('common/lib/ruby.sh'));

    for (final String script in <String>['release_ios.sh', 'upload_ipa.sh']) {
      expect(
        File('$scripts/$script').readAsStringSync(),
        contains('ensure_utf8_locale'),
        reason: '$script hands a lane whatever locale the caller had',
      );
    }

    // The app's pre-build target runs the lane directly, so it carries its own guard.
    expect(guard, greaterThanOrEqualTo(0));
    expect(lane, greaterThan(guard));
  });
}
