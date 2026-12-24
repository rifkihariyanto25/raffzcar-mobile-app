import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import 'auth_screen.dart';
import 'booking_screen.dart';
import 'common.dart';

class HomeScreen extends StatefulWidget {
  final Api api;
  const HomeScreen({super.key, required this.api});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  Future<void> _logout() async {
    try {
      await widget.api.logout();
    } on ApiException {
      // Sesi lokal tetap dihapus walau server tidak terjangkau.
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => AuthScreen(api: widget.api)));
  }

  Widget _car(BuildContext context, Car car) {
    final photo = car.photo;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photo != null)
            Image.network(
              '$apiUrl/storage/$photo',
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ListTile(
            title: Text(car.name),
            subtitle: Text(
                '${car.type}, ${car.year}\n${rupiah(car.pricePerDay)} per hari'),
            isThreeLine: true,
            trailing: ElevatedButton(
              onPressed: car.available
                  ? () async {
                      final booked = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                              builder: (_) =>
                                  BookingScreen(api: widget.api, car: car)));
                      if (booked == true && mounted) setState(() => _tab = 1);
                    }
                  : null,
              child: Text(car.available ? 'Pesan' : 'Tidak tersedia'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _booking(BuildContext context, Booking b) {
    return Card(
      child: ListTile(
        title: Text(b.carName),
        subtitle: Text(
            '${b.startDate} sampai ${b.endDate}\n${rupiah(b.totalPrice)}\n${b.statusLabel}'),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Daftar mobil' : 'Pesanan saya'),
        actions: [
          IconButton(
            onPressed: _logout,
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _tab == 0
          ? RemoteList<Car>(
              key: const ValueKey('cars'),
              load: widget.api.cars,
              itemBuilder: _car,
              emptyText: 'Belum ada mobil.',
            )
          : RemoteList<Booking>(
              key: const ValueKey('bookings'),
              load: widget.api.myBookings,
              itemBuilder: _booking,
              emptyText: 'Belum ada pesanan.',
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.directions_car), label: 'Mobil'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: 'Pesanan'),
        ],
      ),
    );
  }
}
