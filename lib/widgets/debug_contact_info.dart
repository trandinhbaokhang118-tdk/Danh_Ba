import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/contacts/data/supabase_contact_repository.dart';

/// Widget debug để kiểm tra kết nối Supabase và số lượng contacts
class DebugContactInfo extends StatefulWidget {
  const DebugContactInfo({super.key});

  @override
  State<DebugContactInfo> createState() => _DebugContactInfoState();
}

class _DebugContactInfoState extends State<DebugContactInfo> {
  String _status = 'Đang kiểm tra...';
  int _count = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() => _loading = true);
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      if (user == null) {
        setState(() {
          _status = '❌ Chưa đăng nhập';
          _loading = false;
        });
        return;
      }

      final repo = SupabaseContactRepository(client);
      final contacts = await repo.list(limit: 100);

      setState(() {
        _status = '✅ Đã kết nối - User: ${user.email}';
        _count = contacts.length;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _status = '❌ Lỗi: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, size: 20, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'Trạng thái Database',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: _loading ? null : _checkStatus,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            Text(_status),
            const SizedBox(height: 4),
            Text('Số liên hệ: $_count'),
            if (_count == 0) ...[
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  try {
                    final userId =
                        Supabase.instance.client.auth.currentUser?.id;
                    if (userId != null) {
                      final repo = SupabaseContactRepository(
                        Supabase.instance.client,
                      );
                      await repo.seedIfEmpty(userId);
                      _checkStatus();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đã thêm dữ liệu mẫu')),
                        );
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                    }
                  }
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Thêm dữ liệu mẫu'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
