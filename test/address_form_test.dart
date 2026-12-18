import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/features/settings/controllers/addresses_controller.dart';
import 'package:localbrand/features/settings/controllers/settings_controllers.dart';
import 'package:localbrand/features/settings/data/cambodia_geo_repository.dart';
import 'package:localbrand/features/settings/widgets/address_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CambodiaGeoRepository (Offline 4-level Bundled Gazetteer)', () {
    test('loads all 25 provinces and cascading Kampong Thom districts, communes, villages', () async {
      final repo = CambodiaGeoRepository();

      final provinces = await repo.fetchProvinces();
      expect(provinces.length, 25);

      final kampongThom = provinces.firstWhere((p) => p.code == '06');
      expect(kampongThom.nameEn, 'Kampong Thom');

      final districts = await repo.fetchDistricts('06');
      expect(districts, isNotEmpty);

      final communes = await repo.fetchCommunes(districts.first.code);
      expect(communes, isNotEmpty);

      final villages = await repo.fetchVillages(communes.first.code);
      expect(villages, isNotEmpty);
    });
  });

  group('AddressFormScreen', () {
    testWidgets(
      'replaces ChoiceChip with label TextField and loads 4-level Pickers offline',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: AddressFormScreen())),
        );
        await tester.pumpAndSettle();

        // ChoiceChip (ផ្ទះ / ការិយាល័យ) must be removed
        expect(find.byType(ChoiceChip), findsNothing);
        expect(find.text('ឈ្មោះទីតាំង / ស្លាកអាសយដ្ឋាន *'), findsOneWidget);

        // All 4 levels must use AddressPickerTile
        expect(find.byType(AddressPickerTile), findsNWidgets(4));
        expect(find.text('រាជធានី / ខេត្ត *'), findsOneWidget);
        expect(find.text('ខណ្ឌ / ស្រុក *'), findsOneWidget);
        expect(find.text('ឃុំ / សង្កាត់ *'), findsOneWidget);
        expect(find.text('ភូមិ *'), findsOneWidget);

        // Scroll down to Delivery Service section and verify only VET Express & J&T Express are shown
        await tester.scrollUntilVisible(
          find.text('VET Express'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('VET Express'), findsOneWidget);
        expect(find.text('J&T Express'), findsOneWidget);
        expect(find.text('GrabExpress'), findsNothing);
        expect(find.text('BlueExpress'), findsNothing);
      },
    );

    test('AddressesNotifier seeds from customerProfileProvider when stored list is empty', () async {
      SharedPreferences.setMockInitialValues({
        'stored_addresses_v1': '[]',
        'localbrand-profile': jsonEncode({
          'name': 'Pa Panha',
          'phone': '0969859006',
          'district': 'Stoung',
          'address': 'k13, Thlok',
        }),
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(addressesProvider);
      container.read(customerProfileProvider);
      await Future<void>.delayed(const Duration(milliseconds: 80));

      final addresses = container.read(addressesProvider);
      expect(addresses, hasLength(1));
      expect(addresses.first.recipientName, 'Pa Panha');
      expect(addresses.first.streetAddress, 'k13, Thlok');
    });
  });
}
