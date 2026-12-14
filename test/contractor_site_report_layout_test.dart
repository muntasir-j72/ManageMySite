import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manage_my_site/data/mock_data.dart';
import 'package:manage_my_site/models/user.dart';
import 'package:manage_my_site/screens/reports/geo_tagged_report_screen.dart';
import 'package:manage_my_site/services/storage_service.dart';
import 'package:manage_my_site/state/app_state.dart';
import 'package:provider/provider.dart';

class _TestStorageService extends StorageService {
  const _TestStorageService();

  @override
  Future<void> saveSession(UserRole role, {required bool rememberMe}) async {}
}

void main() {
  testWidgets('site report screen fits narrow phone and tablet layouts', (
    tester,
  ) async {
    final appState = AppState(storageService: const _TestStorageService());
    await appState.login(role: UserRole.contractor, rememberMe: false);
    appState.selectProject(MockData.projects.last);

    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final width in [320.0, 390.0, 768.0]) {
      tester.view.physicalSize = Size(width, 820);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: const MaterialApp(home: GeoTaggedSiteReportScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final reportDetails = find.text('REPORT DETAILS');
      await tester.ensureVisible(reportDetails);
      await tester.pumpAndSettle();

      expect(find.text('Site Report'), findsOneWidget);
      expect(find.text('Capture Site Photo'), findsOneWidget);
      expect(find.text('LOCATION'), findsOneWidget);
      expect(reportDetails, findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport width: $width');
    }

    appState.dispose();
  });
}
