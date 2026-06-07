import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ReproApp());
}

class ReproApp extends StatelessWidget {
  const ReproApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ReproScreen());
  }
}

class ReproScreen extends StatefulWidget {
  const ReproScreen({super.key});

  @override
  State<ReproScreen> createState() => _ReproScreenState();
}

class _ReproScreenState extends State<ReproScreen> {
  bool? isSurfaceControlEnabled;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.android) {
      HybridAndroidViewController.checkIfSupported().then((value) {
        print('[HCPP_REPRO] surfaceControlEnabled=$value');
        setState(() => isSurfaceControlEnabled = value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = isSurfaceControlEnabled == null
        ? 'checking HCPP support...'
        : 'surfaceControlEnabled=$isSurfaceControlEnabled';

    return Scaffold(
      appBar: AppBar(
        title: const Text('HCPP transparent EditText loupe repro'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusChip(text: status),
          const SizedBox(height: 16),
          const Text(
            'Long-press or drag text in both fields. The transparent native '
            'EditText visually shows the purple Flutter background behind it, '
            'but the Android magnifier does not show that composited result.',
          ),
          const SizedBox(height: 24),
          const ReproField(
            title: 'Transparent native EditText over Flutter purple background',
            mode: NativeEditTextMode.transparent,
          ),
          const SizedBox(height: 32),
          const ReproField(
            title: 'Opaque native EditText over Flutter purple background',
            mode: NativeEditTextMode.opaque,
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String text;

  const StatusChip({required this.text, super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(text, style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}

class ReproField extends StatelessWidget {
  final String title;
  final NativeEditTextMode mode;

  const ReproField({required this.title, required this.mode, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade100,
            border: Border.all(color: Colors.deepPurple.shade300),
          ),
          child: SizedBox(height: 150, child: NativeEditTextView(mode: mode)),
        ),
      ],
    );
  }
}

enum NativeEditTextMode { transparent, opaque }

class NativeEditTextView extends StatelessWidget {
  final NativeEditTextMode mode;

  const NativeEditTextView({required this.mode, super.key});

  static const viewType = 'native-edit-text';

  @override
  Widget build(BuildContext context) {
    return PlatformViewLink(
      viewType: viewType,
      surfaceFactory: (context, controller) {
        return AndroidViewSurface(
          controller: controller as AndroidViewController,
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
        );
      },
      onCreatePlatformView: (params) {
        return PlatformViewsService.initHybridAndroidView(
            id: params.id,
            viewType: viewType,
            layoutDirection: TextDirection.ltr,
            creationParams: {'mode': mode.name},
            creationParamsCodec: const StandardMessageCodec(),
            onFocus: () => params.onFocusChanged(true),
          )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..create();
      },
    );
  }
}
