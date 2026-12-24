import 'package:flutter/material.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// Daftar dengan keadaan memuat, gagal, kosong, dan tarik untuk memuat ulang.
class RemoteList<T> extends StatefulWidget {
  final Future<List<T>> Function() load;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyText;

  const RemoteList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyText,
  });

  @override
  State<RemoteList<T>> createState() => _RemoteListState<T>();
}

class _RemoteListState<T> extends State<RemoteList<T>> {
  late Future<List<T>> _items = widget.load();

  Future<void> _reload() async {
    setState(() {
      _items = widget.load();
    });
    try {
      await _items;
    } catch (_) {
      // Ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _items,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${snapshot.error}', textAlign: TextAlign.center),
                TextButton(
                    onPressed: _reload, child: const Text('Coba lagi')),
              ],
            ),
          );
        }
        final items = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            padding: const EdgeInsets.all(12),
            physics: const AlwaysScrollableScrollPhysics(),
            children: items.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: Center(child: Text(widget.emptyText)),
                    )
                  ]
                : [for (final item in items) widget.itemBuilder(context, item)],
          ),
        );
      },
    );
  }
}
