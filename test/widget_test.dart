import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/app.dart';
import 'package:lomba_lomba/models/event.dart';
import 'package:lomba_lomba/pages/tv_code_page.dart';

void main() {
  testWidgets('show the server TV code without a playback form', (
    tester,
  ) async {
    final event = Event(
      1,
      'Pekan Olahraga',
      DateTime(2027),
      '',
      tvCode: '52784',
    );
    await tester.pumpWidget(MaterialApp(home: TvCodePage(event: event)));
    expect(find.text('52784'), findsOneWidget);
    expect(find.text('Kode demo'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets(
    'validate, cancel confirmation, then add and filter a competition',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const LombaApp());
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Kelola lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kelola lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah lomba'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Simpan lomba'));
      await tester.tap(find.text('Simpan lomba'));
      await tester.pumpAndSettle();
      expect(find.text('Nama lomba wajib diisi'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Balap Karung');
      await tester.tap(find.text('Simpan lomba'));
      await tester.pumpAndSettle();
      expect(find.text('Nama lomba sudah ada di acara ini'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Balap Kelereng');
      await tester.tap(find.text('Simpan lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah lomba'), findsOneWidget);
      await tester.tap(find.text('Simpan lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambahkan'));
      await tester.pumpAndSettle();
      expect(find.text('3 lomba'), findsOneWidget);
      expect(find.text('Balap Kelereng'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Tim'));
      await tester.pumpAndSettle();
      expect(find.text('Balap Kelereng'), findsNothing);
      expect(find.text('Tarik Tambang'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'participants stay with their competition and reject duplicate names',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const LombaApp());
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Kelola lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kelola lomba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Balap Karung'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah peserta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Nama peserta wajib diisi'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), ' Andi ');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Andi'), findsOneWidget);
      await tester.tap(find.text('Tambah peserta'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'andi');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Peserta sudah terdaftar di lomba ini'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Balap Karung'));
      await tester.pumpAndSettle();
      expect(find.text('Andi'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tarik Tambang'));
      await tester.pumpAndSettle();
      expect(find.text('Andi'), findsNothing);
      await tester.tap(find.text('Tambah tim'));
      await tester.pumpAndSettle();
      expect(find.text('Nama tim'), findsWidgets);
      await tester.enterText(find.byType(TextFormField), 'Tim Melati');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Tim Melati'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'create, edit, and delete an event independently of the demo event',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const LombaApp());
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tambah acara'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan acara'));
      await tester.pumpAndSettle();
      expect(find.text('Nama acara wajib diisi'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Agustusan Kantor',
      );
      await tester.tap(find.text('Simpan acara'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agustusan Kantor'));
      await tester.pumpAndSettle();
      expect(find.text('0 lomba'), findsOneWidget);
      await tester.tap(find.byTooltip('Edit acara'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Lomba Kantor');
      await tester.tap(find.text('Simpan acara'));
      await tester.pumpAndSettle();
      expect(find.text('Lomba Kantor'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus acara'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Lomba Kantor'), findsNothing);
      await tester.tap(find.text('Agustusan Warga'));
      await tester.pumpAndSettle();
      expect(find.text('2 lomba'), findsOneWidget);
    },
  );
  testWidgets('go from participant entry to champion and check the TV code', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LombaApp());

    Future<void> tapText(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tapText('Masuk');
    await tapText('Kelola lomba');
    await tapText('Balap Karung');
    for (final name in ['Andi', 'Rizki']) {
      await tapText('Tambah peserta');
      await tester.enterText(find.byType(TextFormField), name);
      await tapText('Simpan');
    }
    await tapText('Bagan pertandingan');
    await tapText('Buat bagan');
    await tapText('Acak ulang');
    await tapText('Mulai pertandingan');
    expect(find.text('Acak ulang'), findsNothing);
    await tapText('Catat hasil');
    await tapText('Simpan hasil');
    expect(find.text('Pilih pemenang.'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Andi').last);
    await tester.pumpAndSettle();
    await tapText('Simpan hasil');
    expect(find.text('Juara · Andi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tambah peserta'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kode TV'));
    await tester.pumpAndSettle();
    expect(find.text('Kode demo'), findsOneWidget);
    expect(find.text('10000'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Juara · Andi'), findsNothing);
    expect(find.text('Final'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });
  testWidgets('start with login and return there after logout', (tester) async {
    await tester.pumpWidget(const LombaApp());
    expect(find.text('Acara saya'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Panitia'), findsOneWidget);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Acara saya'), findsNothing);
  });
}
