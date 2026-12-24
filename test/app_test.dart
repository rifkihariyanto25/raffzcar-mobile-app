import 'package:flutter_test/flutter_test.dart';
import 'package:raffzcarlagi/api.dart';
import 'package:raffzcarlagi/main.dart';
import 'package:raffzcarlagi/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  test('hanya status yang berubah yang diberitahukan', () {
    Booking booking(int id, String status) => Booking.fromJson({
          'id': id,
          'start_date': '2027-01-01',
          'end_date': '2027-01-02',
          'total_price': 600000,
          'status': status,
        });
    final changed = changedBookings({'1': 'pending', '2': 'paid'},
        [booking(1, 'confirmed'), booking(2, 'paid'), booking(3, 'pending')]);
    expect(changed.map((b) => b.id), [1]);
  });

  testWidgets('layar awal adalah halaman masuk', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(RaffzCarApp(api: Api()));
    await tester.pumpAndSettle();
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
  });
}
