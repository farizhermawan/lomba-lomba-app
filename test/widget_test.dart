import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lomba_lomba/app.dart';
import 'package:lomba_lomba/repositories/event_repository.dart';
import 'package:lomba_lomba/models/event.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:lomba_lomba/services/api.dart';
import 'package:lomba_lomba/pages/tv_code_dialog.dart';

extension DemoActions on WidgetTester {
  Future<void> tapText(String label) async {
    await tap(find.text(label));
    await pumpAndSettle();
  }

  Future<void> tapIcon(String label) async {
    await tap(find.byTooltip(label));
    await pumpAndSettle();
  }

  Future<void> back() async {
    await pageBack();
    await pumpAndSettle();
  }

  Future<void> login() async {
    await binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => binding.setSurfaceSize(null));
    await pumpWidget(
      const LombaApp(createRepository: EventRepository.beforeRegistration),
    );
    await tapText('Masuk');
  }

  Future<void> openEvent() async {
    await login();
    await ensureVisible(find.text('Kelola lomba'));
    await pumpAndSettle();
    await tapText('Kelola lomba');
  }

  Future<void> competitionForm() async {
    await openEvent();
    await tapText('Tambah lomba');
    await ensureVisible(find.text('Simpan lomba'));
  }

  Future<void> openRace() async {
    await openEvent();
    await tapText('Balap Karung');
  }

  Future<void> addPlayer(String name) async {
    await tapText('Tambah peserta');
    await enterText(find.byType(TextFormField), name);
    await tapText('Simpan');
  }

  Future<void> newEvent() async {
    await login();
    await tapText('Tambah acara');
    await enterText(find.byType(TextFormField).first, 'Agustusan Kantor');
    await tapText('Simpan acara');
    await tapText('Agustusan Kantor');
  }

  Future<void> prepareFinal() async {
    await openRace();
    await addPlayer('Andi');
    await addPlayer('Rizki');
    await tapText('Bagan pertandingan');
    await tapText('Buat bagan');
    await tapText('Acak ulang');
  }

  Future<void> openResult() async {
    await prepareFinal();
    await tapText('Mulai pertandingan');
    await tapText('Catat hasil');
  }

  Future<void> selectAndi() async {
    await tap(find.byType(DropdownButtonFormField<int>));
    await pumpAndSettle();
    await tap(find.text('Andi').last);
    await pumpAndSettle();
  }

  Future<void> finishRace() async {
    await openResult();
    await selectAndi();
    await tapText('Simpan hasil');
  }
}

void main() {
  testWidgets('bagan awal Balap Karung menampilkan Dimas sebagai juara', (
    tester,
  ) async {
    // Arrange
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const LombaApp(createRepository: EventRepository.new),
    );
    await tester.tapText('Masuk');
    await tester.tapText('Kelola lomba');
    await tester.tapText('Balap Karung');

    // Act
    await tester.tapText('Bagan pertandingan');

    // Assert
    expect(find.text('Juara · Dimas'), findsOneWidget);
    expect(find.text('Acak ulang'), findsNothing);
  });

  testWidgets('kode TV dari server tampil tanpa form pemutaran', (
    tester,
  ) async {
    // Arrange
    final event = Event(1, 'Pekan Olahraga', DateTime(2027), '');
    final api = Api(
      token: 'test',
      client: MockClient(
        (_) async => http.Response(
          '{"id":"test","code":"527841","status":"ready","remaining":120}',
          200,
        ),
      ),
    );
    addTearDown(api.close);

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: TvCodeDialog(event: event, api: api),
      ),
    );
    await tester.pumpAndSettle();
    // Assert
    expect(find.text('527841'), findsOneWidget);
    expect(find.text('Kode demo'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('nama lomba wajib diisi', (tester) async {
    // Arrange
    await tester.competitionForm();

    // Act
    await tester.tapText('Simpan lomba');

    // Assert
    expect(find.text('Nama lomba wajib diisi'), findsOneWidget);
  });

  testWidgets('nama lomba tidak boleh sama', (tester) async {
    // Arrange
    await tester.competitionForm();
    await tester.enterText(find.byType(TextFormField).first, 'Balap Karung');

    // Act
    await tester.tapText('Simpan lomba');

    // Assert
    expect(find.text('Nama lomba sudah ada di acara ini'), findsOneWidget);
  });

  testWidgets('membatalkan konfirmasi kembali ke form', (tester) async {
    // Arrange
    await tester.competitionForm();
    await tester.enterText(find.byType(TextFormField).first, 'Balap Kelereng');
    await tester.tapText('Simpan lomba');

    // Act
    await tester.tapText('Kembali');

    // Assert
    expect(find.text('Tambah lomba'), findsOneWidget);
    expect(find.text('Balap Kelereng'), findsOneWidget);
  });

  testWidgets('lomba baru muncul setelah konfirmasi', (tester) async {
    // Arrange
    await tester.competitionForm();
    await tester.enterText(find.byType(TextFormField).first, 'Balap Kelereng');
    await tester.tapText('Simpan lomba');
    await tester.tapText('Kembali');
    await tester.tapText('Simpan lomba');

    // Act
    await tester.tapText('Tambahkan');

    // Assert
    expect(find.text('3 lomba'), findsOneWidget);
    expect(find.text('Balap Kelereng'), findsOneWidget);
  });

  testWidgets('filter tim menyembunyikan lomba individu', (tester) async {
    // Arrange
    await tester.competitionForm();
    await tester.enterText(find.byType(TextFormField).first, 'Balap Kelereng');
    await tester.tapText('Simpan lomba');
    await tester.tapText('Tambahkan');

    // Act
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tim'));
    await tester.pumpAndSettle();
    // Assert
    expect(find.text('Balap Kelereng'), findsNothing);
    expect(find.text('Tarik Tambang'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nama peserta wajib diisi', (tester) async {
    // Arrange
    await tester.openRace();
    await tester.tapText('Tambah peserta');

    // Act
    await tester.tapText('Simpan');

    // Assert
    expect(find.text('Nama peserta wajib diisi'), findsOneWidget);
  });

  testWidgets('spasi di awal dan akhir nama peserta dihapus', (tester) async {
    // Arrange
    await tester.openRace();
    await tester.tapText('Tambah peserta');
    await tester.enterText(find.byType(TextFormField).first, ' Andi ');

    // Act
    await tester.tapText('Simpan');

    // Assert
    expect(find.text('Andi'), findsOneWidget);
  });

  testWidgets('perbedaan huruf kapital tidak membuat peserta baru', (
    tester,
  ) async {
    // Arrange
    await tester.openRace();
    await tester.tapText('Tambah peserta');
    await tester.enterText(find.byType(TextFormField).first, ' Andi ');
    await tester.tapText('Simpan');
    await tester.tapText('Tambah peserta');
    await tester.enterText(find.byType(TextFormField).first, 'andi');

    // Act
    await tester.tapText('Simpan');

    // Assert
    expect(find.text('Peserta sudah terdaftar di lomba ini'), findsOneWidget);
  });

  testWidgets('peserta tetap ada saat lomba dibuka kembali', (tester) async {
    // Arrange
    await tester.openRace();
    await tester.tapText('Tambah peserta');
    await tester.enterText(find.byType(TextFormField).first, ' Andi ');
    await tester.tapText('Simpan');
    await tester.back();

    // Act
    await tester.tapText('Balap Karung');

    // Assert
    expect(find.text('Andi'), findsOneWidget);
  });

  testWidgets('peserta tidak muncul di lomba lain', (tester) async {
    // Arrange
    await tester.openRace();
    await tester.tapText('Tambah peserta');
    await tester.enterText(find.byType(TextFormField).first, ' Andi ');
    await tester.tapText('Simpan');
    await tester.back();

    // Act
    await tester.tapText('Tarik Tambang');

    // Assert
    expect(find.text('Andi'), findsNothing);
  });

  testWidgets('lomba tim memakai label nama tim', (tester) async {
    // Arrange
    await tester.openEvent();
    await tester.tapText('Tarik Tambang');

    // Act
    await tester.tapText('Tambah tim');

    // Assert
    expect(find.text('Nama tim'), findsWidgets);
  });

  testWidgets('tim baru muncul setelah disimpan', (tester) async {
    // Arrange
    await tester.openEvent();
    await tester.tapText('Tarik Tambang');
    await tester.tapText('Tambah tim');
    await tester.enterText(find.byType(TextFormField).first, 'Tim Melati');

    // Act
    await tester.tapText('Simpan');

    // Assert
    expect(find.text('Tim Melati'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nama acara wajib diisi', (tester) async {
    // Arrange
    await tester.login();
    await tester.tapText('Tambah acara');

    // Act
    await tester.tapText('Simpan acara');

    // Assert
    expect(find.text('Nama acara wajib diisi'), findsOneWidget);
  });

  testWidgets('acara baru belum memiliki lomba', (tester) async {
    // Arrange
    await tester.login();
    await tester.tapText('Tambah acara');
    await tester.enterText(
      find.byType(TextFormField).first,
      'Agustusan Kantor',
    );

    // Act
    await tester.tapText('Simpan acara');
    await tester.tapText('Agustusan Kantor');

    // Assert
    expect(find.text('0 lomba'), findsOneWidget);
  });

  testWidgets('nama acara berubah setelah disimpan', (tester) async {
    // Arrange
    await tester.newEvent();
    await tester.tapIcon('Edit acara');
    await tester.enterText(find.byType(TextFormField).first, 'Lomba Kantor');

    // Act
    await tester.tapText('Simpan acara');

    // Assert
    expect(find.text('Lomba Kantor'), findsOneWidget);
  });

  testWidgets('menghapus acara kantor tetap menyisakan acara warga', (
    tester,
  ) async {
    // Arrange
    await tester.newEvent();
    await tester.tapIcon('Edit acara');
    await tester.enterText(find.byType(TextFormField).first, 'Lomba Kantor');
    await tester.tapText('Simpan acara');
    await tester.tapIcon('Hapus acara');

    // Act
    await tester.tapText('Hapus');

    // Assert
    expect(find.text('Lomba Kantor'), findsNothing);
    expect(find.text('Pekan Olahraga'), findsOneWidget);
  });

  testWidgets('lomba warga tetap utuh setelah acara kantor dihapus', (
    tester,
  ) async {
    // Arrange
    await tester.newEvent();
    await tester.tapIcon('Hapus acara');
    await tester.tapText('Hapus');

    // Act
    await tester.tapText('Pekan Olahraga');

    // Assert
    expect(find.text('2 lomba'), findsOneWidget);
  });

  testWidgets('bagan terkunci saat final dimulai', (tester) async {
    // Arrange
    await tester.prepareFinal();

    // Act
    await tester.tapText('Mulai pertandingan');

    // Assert
    expect(find.text('Acak ulang'), findsNothing);
    expect(find.text('Catat hasil'), findsOneWidget);
  });

  testWidgets('hasil tanpa pemenang ditolak', (tester) async {
    // Arrange
    await tester.openResult();

    // Act
    await tester.tapText('Simpan hasil');

    // Assert
    expect(find.text('Pilih pemenang.'), findsOneWidget);
  });

  testWidgets('Andi menjadi juara setelah panitia memperbaiki input', (
    tester,
  ) async {
    // Arrange
    await tester.openResult();
    await tester.tapText('Simpan hasil');
    await tester.selectAndi();

    // Act
    await tester.tapText('Simpan hasil');

    // Assert
    expect(find.text('Juara · Andi'), findsOneWidget);
  });

  testWidgets('peserta tidak bisa ditambahkan setelah final', (tester) async {
    // Arrange
    await tester.finishRace();

    // Act
    await tester.back();

    // Assert
    expect(find.text('Tambah peserta'), findsNothing);
  });

  testWidgets('dialog kode TV tidak menayangkan hasil final', (tester) async {
    // Arrange
    await tester.finishRace();
    await tester.back();
    await tester.back();

    // Act
    await tester.tapIcon('Kode TV');

    // Assert
    expect(find.text('Kode demo'), findsNothing);
    expect(find.textContaining('tersimpan di HP'), findsNothing);
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.text('Pekan Olahraga')),
      findsOneWidget,
    );
    expect(find.byType(SelectableText), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Juara · Andi'), findsNothing);
    expect(find.text('Final'), findsNothing);
  });

  testWidgets('menutup kode TV kembali ke detail acara', (tester) async {
    // Arrange
    await tester.openEvent();
    await tester.tapIcon('Kode TV');

    // Act
    await tester.tapText('Tutup');

    // Assert
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Detail acara'), findsOneWidget);
  });

  testWidgets('aplikasi dibuka di halaman masuk', (tester) async {
    // Arrange
    const app = LombaApp(createRepository: EventRepository.new);
    // Act
    await tester.pumpWidget(app);
    // Assert
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.textContaining('panitia demo'), findsNothing);
    expect(find.text('Acara saya'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('panitia masuk ke beranda', (tester) async {
    // Arrange
    await tester.pumpWidget(
      const LombaApp(createRepository: EventRepository.new),
    );
    // Act
    await tester.tapText('Masuk');

    // Assert
    expect(find.text('Halo, Panitia'), findsOneWidget);
  });

  testWidgets('keluar mengembalikan panitia ke halaman masuk', (tester) async {
    // Arrange
    await tester.login();
    await tester.tapIcon('Profil');

    // Act
    await tester.tapText('Keluar');

    // Assert
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Acara saya'), findsNothing);
  });
}
