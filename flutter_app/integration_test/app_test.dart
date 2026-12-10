// Runs the end-to-end journeys on a device, emulator, desktop or browser:
//
//   flutter test integration_test            (desktop / attached device)
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_test.dart -d chrome
//
// The app talks to an in-memory Resonance API so the journeys are
// deterministic; `live_backend_test.dart` covers a running server.

import 'package:integration_test/integration_test.dart';

import '../test/flows/app_flows.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  defineAppFlows();
}
