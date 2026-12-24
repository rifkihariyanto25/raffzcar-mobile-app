import 'package:flutter_test/flutter_test.dart';
import 'package:raffzcarlagi/api.dart';
import 'package:raffzcarlagi/main.dart';
import 'package:raffzcarlagi/models.dart';

void main() {
  test('hari sewa dihitung inklusif', () {
    expect(rentalDays(DateTime(2027, 1, 1), DateTime(2027, 1, 1)), 1);
    expect(rentalDays(DateTime(2027, 1, 30), DateTime(2027, 2, 2)), 4);
  });

  test('format rupiah dan tanggal', () {
    expect(rupiah(0), 'Rp0');
    expect(rupiah(1250000), 'Rp1.250.000');
    expect(apiDate(DateTime(2027, 3, 5)), '2027-03-05');
  });

  testWidgets('layar awal adalah halaman masuk', (tester) async {
    await tester.pumpWidget(RaffzCarApp(api: Api()));
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
  });
}
