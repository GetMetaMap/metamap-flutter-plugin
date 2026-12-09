import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metamap_plugin_flutter/Result.dart';
import 'package:metamap_plugin_flutter/metamap_plugin_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('mati_flutter');
  const codec = StandardMethodCodec();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> outgoing;

  /// Simulates a call coming from the Android/iOS side of the plugin.
  Future<void> emitFromNative(String method, Object? arguments) {
    return messenger.handlePlatformMessage(
      channel.name,
      codec.encodeMethodCall(MethodCall(method, arguments)),
      (_) {},
    );
  }

  /// Swallows the result so a flow left pending by one test cannot surface as
  /// an unhandled error once the next test starts a new flow.
  void ignore(Future<Result> future) {
    future.then((_) {}, onError: (_) {});
  }

  Map<String, dynamic> metadataOf(MethodCall call) {
    return Map<String, dynamic>.from(
      (call.arguments as Map)['metadata'] as Map,
    );
  }

  setUp(() {
    outgoing = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      outgoing.add(call);
      return null;
    });
    MetaMapFlutter.onCreated = null;
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    MetaMapFlutter.onCreated = null;
  });

  group('showMetaMapFlow arguments', () {
    test('forwards every argument to the native showMatiFlow call', () async {
      ignore(MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
        configurationId: "CONFIG",
        encryptionConfigurationId: "ENCRYPTION",
      ));
      await pumpEventQueue();

      expect(outgoing, hasLength(1));
      expect(outgoing.single.method, "showMatiFlow");

      final args = outgoing.single.arguments as Map;
      expect(args['clientId'], "CLIENT");
      expect(args['flowId'], "FLOW");
      expect(args['configurationId'], "CONFIG");
      expect(args['encryptionConfigurationId'], "ENCRYPTION");

      await emitFromNative("cancelled", "V I");
    });

    test('sends sdkType even when no metadata is supplied', () async {
      ignore(MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
      ));
      await pumpEventQueue();

      expect(metadataOf(outgoing.single), {"sdkType": "flutter"});

      await emitFromNative("cancelled", "V I");
    });

    test('keeps caller metadata and adds sdkType', () async {
      ignore(MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
        metadata: {"fixedLanguage": "es", "buttonColor": "#FFFFFF"},
      ));
      await pumpEventQueue();

      expect(metadataOf(outgoing.single), {
        "fixedLanguage": "es",
        "buttonColor": "#FFFFFF",
        "sdkType": "flutter",
      });

      await emitFromNative("cancelled", "V I");
    });

    test('passes phone pre-fill keys through untouched', () async {
      ignore(MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
        metadata: {"phoneCountryCode": "PE", "phoneNumber": "912345678"},
      ));
      await pumpEventQueue();

      final metadata = metadataOf(outgoing.single);
      expect(metadata["phoneCountryCode"], "PE");
      expect(metadata["phoneNumber"], "912345678");

      await emitFromNative("cancelled", "V I");
    });
  });

  group('native callbacks', () {
    test('success completes with ResultSuccess', () async {
      final future = MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
      );
      await pumpEventQueue();

      await emitFromNative("success", "VERIFICATION_ID IDENTITY_ID");

      final result = await future;
      expect(result, isA<ResultSuccess>());
      expect((result as ResultSuccess).verificationId, "VERIFICATION_ID");
      expect(result.identityId, "IDENTITY_ID");
    });

    test('cancelled completes with ResultCancelled', () async {
      final future = MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
      );
      await pumpEventQueue();

      await emitFromNative("cancelled", "VERIFICATION_ID IDENTITY_ID");

      final result = await future;
      expect(result, isA<ResultCancelled>());
      expect((result as ResultCancelled).verificationId, "VERIFICATION_ID");
      expect(result.identityId, "IDENTITY_ID");
    });

    // Android sends `invokeMethod("cancelled", null)` when the flow is
    // dismissed, so a null payload must still resolve the flow.
    test('cancelled with null arguments still completes', () async {
      final future = MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
      );
      await pumpEventQueue();

      await emitFromNative("cancelled", null);

      final result = await future;
      expect(result, isA<ResultCancelled>());
      expect((result as ResultCancelled).verificationId, "");
      expect(result.identityId, "");
    });

    test('created notifies onCreated without completing the flow', () async {
      ResultCreated? created;
      MetaMapFlutter.onCreated = (result) => created = result;

      final future = MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
      );
      await pumpEventQueue();

      await emitFromNative("created", "VERIFICATION_ID IDENTITY_ID");

      expect(created, isNotNull);
      expect(created!.verificationId, "VERIFICATION_ID");
      expect(created!.identityId, "IDENTITY_ID");

      var completed = false;
      future.then((_) => completed = true, onError: (_) => completed = true);
      await pumpEventQueue();
      expect(completed, isFalse,
          reason: "'created' is a progress event, not a terminal result");

      await emitFromNative("success", "VERIFICATION_ID IDENTITY_ID");
      expect(await future, isA<ResultSuccess>());
    });

    test('a second success after completion is ignored', () async {
      final future = MetaMapFlutter.showMetaMapFlow(
        clientId: "CLIENT",
        flowId: "FLOW",
      );
      await pumpEventQueue();

      await emitFromNative("success", "V1 I1");
      await emitFromNative("success", "V2 I2");

      final result = await future as ResultSuccess;
      expect(result.verificationId, "V1");
    });
  });
}
