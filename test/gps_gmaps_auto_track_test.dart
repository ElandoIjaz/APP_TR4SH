import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test23/data/lokasi_service.dart';
import 'package:test23/data/user_account_data.dart';
import 'package:test23/pages/beranda/halaman_beranda.dart';
import 'package:test23/pages/beranda/halaman_peta_cabang.dart';

void main() {
  setUp(() {
    UserAccountData.isGuest = false;
    UserAccountData.isNewAccount = false;
  });

  group('LokasiTrackingService Tests', () {
    test('Initial coordinates and defaults are valid', () {
      expect(LokasiTrackingService.currentLatitude, isNonZero);
      expect(LokasiTrackingService.currentLongitude, isNonZero);
      expect(LokasiTrackingService.currentAccuracy, contains('meter'));
      expect(LokasiTrackingService.currentAddress, isNotEmpty);
      final url = LokasiTrackingService.getGoogleMapsUrl(
        LokasiTrackingService.currentLatitude,
        LokasiTrackingService.currentLongitude,
      );
      expect(url, contains('https://www.google.com/maps/search/?api=1&query='));
    });

    test('updateTrackedLocation updates coordinates and address properly', () {
      const testPlace = LokasiGmapsItem(
        namaTempat: 'Test Place',
        alamatLengkap: 'Jl. Riau No. 99, Bandung',
        kota: 'Bandung',
        kodePos: '40115',
        latitude: -6.908000,
        longitude: 107.619000,
        patokan: 'Depan kafe',
      );

      LokasiTrackingService.updateTrackedLocation(
        lat: testPlace.latitude,
        lng: testPlace.longitude,
        address: testPlace.alamatLengkap,
        city: testPlace.kota,
        postalCode: testPlace.kodePos,
        patokan: testPlace.patokan,
      );

      expect(LokasiTrackingService.currentLatitude, testPlace.latitude);
      expect(LokasiTrackingService.currentLongitude, testPlace.longitude);
      expect(LokasiTrackingService.currentAddress, testPlace.alamatLengkap);
      expect(LokasiTrackingService.currentPatokan, testPlace.patokan);
    });
  });

  group('HalamanPetaCabang Tests', () {
    testWidgets(
      'HalamanPetaCabang renders map title, fallback branches, and navigation CTA',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          const MaterialApp(home: HalamanPetaCabang()),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Lokasi Cabang & Rute Bank Sampah'),
          findsOneWidget,
        );
        expect(find.text('Pilih Cabang Bank Sampah'), findsOneWidget);
        expect(
          find.textContaining('Rekomendasi Terdekat:'),
          findsOneWidget,
        );
        expect(
          find.text('Bank Sampah Pusat Sahabat Ibu'),
          findsWidgets,
        );
        expect(
          find.text('Buka Navigasi Turn-by-Turn'),
          findsOneWidget,
        );
      },
    );
  });

  group('HalamanBeranda Map Navigation Tests', () {
    testWidgets('Beranda Cari Cabang button opens HalamanPetaCabang', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: HalamanBeranda()));
      await tester.pumpAndSettle();

      expect(find.text('Cari Cabang'), findsOneWidget);
      await tester.tap(find.text('Cari Cabang'));
      await tester.pumpAndSettle();

      expect(find.byType(HalamanPetaCabang), findsOneWidget);
    });
  });
}
