/// Model data dan aturan sewa, tanpa ketergantungan Flutter agar mudah diuji.
class Car {
  final int id;
  final String name;
  final String type;
  final int year;
  final int pricePerDay;
  final String description;
  final String? photo;
  final bool available;

  Car.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        name = '${j['nama_mobil']}',
        type = '${j['tipe_mobil']}',
        year = int.parse('${j['year']}'),
        pricePerDay = int.parse('${j['harga_per_hari']}'),
        description = (j['description'] ?? '') as String,
        photo = (j['foto_mobil'] ?? j['image']) as String?,
        available = '${j['status']}' == 'true' || '${j['status']}' == '1';
}

class Booking {
  final int id;
  final String carName;
  final String startDate;
  final String endDate;
  final int totalPrice;
  final String status;

  Booking.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        carName = j['car'] == null ? 'Mobil' : '${j['car']['nama_mobil']}',
        startDate = '${j['start_date']}'.split('T').first,
        endDate = '${j['end_date']}'.split('T').first,
        totalPrice = int.parse('${j['total_price']}'),
        status = '${j['status']}';

  String get statusLabel {
    const labels = {
      'pending': 'Menunggu konfirmasi',
      'confirmed': 'Dikonfirmasi',
      'paid': 'Sudah dibayar',
      'cancelled': 'Dibatalkan',
    };
    return labels[status] ?? status;
  }
}

/// Pesanan yang pernah dilihat ([old]: id ke status) dan kini berbeda statusnya.
List<Booking> changedBookings(
        Map<String, dynamic> old, List<Booking> bookings) =>
    bookings
        .where((b) => old['${b.id}'] != null && old['${b.id}'] != b.status)
        .toList();

/// Hari sewa dihitung inklusif: ambil dan kembali di hari yang sama = 1 hari.
int rentalDays(DateTime start, DateTime end) {
  final a = DateTime.utc(start.year, start.month, start.day);
  final b = DateTime.utc(end.year, end.month, end.day);
  return b.difference(a).inDays + 1;
}

String apiDate(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

String rupiah(int value) {
  final digits = '$value';
  final out = StringBuffer('Rp');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return out.toString();
}
