import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_mobile_lapor_bencana/main.dart';

void main() {
  testWidgets('Counter value simulation test', (WidgetTester tester) async {
    // FIX: Hapus parameter sudahLapor karena MyApp sudah kembali normal, bre!
    await tester.pumpWidget(const MyApp());

    // Verifikasi alur widget dasar jika diperlukan
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}