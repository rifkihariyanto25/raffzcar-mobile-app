import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api.dart';
import '../models.dart';
import 'common.dart';

class BookingScreen extends StatefulWidget {
  final Api api;
  final Car car;
  const BookingScreen({super.key, required this.api, required this.car});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _form = GlobalKey<FormState>();
  late final _name =
      TextEditingController(text: '${widget.api.user?['name'] ?? ''}');
  late final _email =
      TextEditingController(text: '${widget.api.user?['email'] ?? ''}');
  final _whatsapp = TextEditingController();
  final _pickup = TextEditingController();
  final _return = TextEditingController();
  final _notes = TextEditingController();
  DateTimeRange? _range;
  final Map<String, XFile> _files = {};
  bool _driver = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _whatsapp, _pickup, _return, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _total => _range == null
      ? 0
      : rentalDays(_range!.start, _range!.end) * widget.car.pricePerDay;

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _range,
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  Future<void> _pickPhoto(String field) async {
    final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (photo != null && mounted) setState(() => _files[field] = photo);
  }

  Widget _photoButton(String field, String label) {
    final photo = _files[field];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        onPressed: () => _pickPhoto(field),
        icon: Icon(photo == null ? Icons.upload_file : Icons.check),
        label: Text(photo == null ? label : photo.name),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final range = _range;
    if (range == null) {
      showMessage(context, 'Pilih tanggal sewa.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.api.book({
        'car_id': '${widget.car.id}',
        'start_date': apiDate(range.start),
        'end_date': apiDate(range.end),
        'pickup_location': _pickup.text.trim(),
        'return_location': _return.text.trim(),
        'nama_lengkap': _name.text.trim(),
        'whatsapp': _whatsapp.text.trim(),
        'email': _email.text.trim(),
        'driver_option': _driver ? 'yes' : 'no',
        'special_notes': _notes.text.trim(),
      }, {
        for (final file in _files.entries) file.key: file.value.path,
      });
      if (!mounted) return;
      showMessage(context, 'Pesanan terkirim.');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, e.message);
    }
  }

  Widget _field(TextEditingController controller, String label,
      {bool required = true, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
        validator: required
            ? (v) => v!.trim().isEmpty ? 'Wajib diisi' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;
    return Scaffold(
      appBar: AppBar(title: Text('Pesan ${widget.car.name}')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: _pickDates,
                child: Text(range == null
                    ? 'Pilih tanggal sewa'
                    : '${apiDate(range.start)} sampai ${apiDate(range.end)}'),
              ),
              const SizedBox(height: 12),
              _field(_name, 'Nama lengkap'),
              _field(_whatsapp, 'Nomor WhatsApp', type: TextInputType.phone),
              _field(_email, 'Email', type: TextInputType.emailAddress),
              _field(_pickup, 'Lokasi pengambilan'),
              _field(_return, 'Lokasi pengembalian'),
              _field(_notes, 'Catatan (opsional)', required: false),
              _photoButton('ktp_image', 'Foto KTP (opsional)'),
              _photoButton('sim_image', 'Foto SIM (opsional)'),
              SwitchListTile(
                title: const Text('Dengan sopir'),
                value: _driver,
                onChanged: (v) => setState(() => _driver = v),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('Total: ${rupiah(_total)}',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? 'Mengirim...' : 'Kirim pesanan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
