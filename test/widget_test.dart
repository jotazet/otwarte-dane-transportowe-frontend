import 'package:flutter_test/flutter_test.dart';

import 'package:otwarte_dane_transportowe_frontend/app.dart';

void main() {
  testWidgets('renders Open Transport Data shell', (tester) async {
    await tester.pumpWidget(const OpenTransportDataApp());

    expect(find.text('Otwarte Dane Transportowe'), findsWidgets);
    expect(find.text('Blog'), findsWidgets);
    expect(find.text('Sprawy'), findsWidgets);
    expect(find.text('Dane'), findsWidgets);
    expect(find.text('Informacje'), findsWidgets);
  });

  testWidgets('switches language to English', (tester) async {
    await tester.pumpWidget(const OpenTransportDataApp());

    await tester.tap(find.text('EN'));
    await tester.pump();

    expect(find.text('Open Transport Data'), findsWidgets);
    expect(find.text('Cases'), findsWidgets);
    expect(find.text('Data'), findsWidgets);
    expect(find.text('Information'), findsWidgets);
  });
}
