// Compiles DigitalKhatt's HarfBuzz fork (single translation unit) and our C API
// into one shared library, bundled as the code asset for the generated bindings.
import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:logging/logging.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    // `flutter run` also runs hooks for data assets only; there is nothing to compile then.
    if (!input.config.buildCodeAssets) return;
    final android = input.config.code.targetOS == OS.android;
    final cbuilder = CBuilder.library(
      name: 'dk_mushaf',
      assetName: 'dk_mushaf_bindings_generated.dart',
      sources: [
        'third_party/harfbuzz/src/harfbuzz.cc',
        'src/dk_mushaf.cc',
      ],
      includes: ['third_party/harfbuzz/src'],
      defines: {'HB_NO_PRAGMA_GCC_DIAGNOSTIC_ERROR': null},
      language: .cpp,
      std: 'c++17',
      // Bundle libc++ into the library instead of shipping libc++_shared.so.
      cppLinkStdLib: android ? 'c++_static' : null,
      // HarfBuzz uses libm (hypotf etc.); Android doesn't link it by default.
      libraries: [if (android) 'm'],
      optimizationLevel: .o2,
      flags: [
        '-fno-exceptions',
        '-fno-rtti',
        // 16 KB page alignment, required for Android 15+ devices.
        if (android) '-Wl,-z,max-page-size=16384',
      ],
    );
    await cbuilder.run(
      input: input,
      output: output,
      logger: Logger('')
        ..level = .WARNING
        // ignore: avoid_print
        ..onRecord.listen((record) => print(record.message)),
    );
  });
}
