import 'package:flutter/material.dart';

class GanDay extends StatefulWidget {
  const GanDay({super.key});

  @override
  State<GanDay> createState() => _GanDayState();
}

class _GanDayState extends State<GanDay> {
  int _selectedFilter = 0; // 0: Tất cả, 1: Cuộc gọi nhỡ
  // Demo data: in a real app, fetch from call log or backend
  // Danh sách cuộc gọi gần đây trống vì chưa có cuộc gọi nào
  final List<_CallItem> _calls = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gần đây'),
        toolbarHeight: 150, // Chiều cao đủ chứa 2 hàng
        automaticallyImplyLeading: false, // Không tự thêm nút quay lại
        // Nội dung tùy chỉnh
        flexibleSpace: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Căn chỉnh bên trái
            children: [
              // Hàng đầu tiên của AppBar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 4.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Nút "Sửa" bên trái
                    TextButton(
                      onPressed: () {
                        // Xử lý nút "Sửa" (chưa có logic cụ thể)
                      },
                      child: const Text(
                        'Sửa',
                        style: TextStyle(color: Colors.blue, fontSize: 20),
                      ),
                    ),
                    // Bộ khung màu bạc mờ chứa hai nút
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onBackground
                            .withOpacity(0.15), // subtle background
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                _selectedFilter = 0; // Chọn "Tất cả"
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 6.0,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedFilter == 0
                                    ? Theme.of(context).colorScheme.onBackground
                                          .withOpacity(0.25)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Text(
                                'Tất cả',
                                style: TextStyle(
                                  color: _selectedFilter == 0
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.onBackground
                                      : Theme.of(context)
                                            .colorScheme
                                            .onBackground
                                            .withOpacity(0.85),
                                  fontSize: 16.0,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 1.0), // Khoảng cách giữa nút
                          InkWell(
                            onTap: () {
                              setState(() {
                                _selectedFilter = 1; // Chọn "Cuộc gọi nhỡ"
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 6.0,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedFilter == 1
                                    ? Theme.of(context).colorScheme.onBackground
                                          .withOpacity(0.25)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Text(
                                'Cuộc gọi nhỡ',
                                style: TextStyle(
                                  color: _selectedFilter == 1
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.onBackground
                                      : Theme.of(context)
                                            .colorScheme
                                            .onBackground
                                            .withOpacity(0.85),
                                  fontSize: 16.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: _buildRecentList(context),
      // default scaffold background handles theme
    );
  }
}

class _CallItem {
  final String name;
  final String phone;
  final String time;
  final bool missed;
  const _CallItem({
    required this.name,
    required this.phone,
    required this.time,
    required this.missed,
  });
}

extension on _GanDayState {
  Widget _buildRecentList(BuildContext context) {
    final items = _selectedFilter == 1
        ? _calls.where((c) => c.missed).toList()
        : _calls;
    if (items.isEmpty) {
      return Center(
        child: Text(
          'Không có cuộc gọi',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.70),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.12),
      ),
      itemBuilder: (context, index) {
        final c = items[index];
        final onBg = Theme.of(context).colorScheme.onBackground;
        final color = c.missed ? Colors.redAccent : onBg;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: onBg.withOpacity(0.10),
            child: Icon(Icons.person, color: onBg.withOpacity(0.70)),
          ),
          title: Text(
            c.name,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${c.phone} • ${c.time}',
            style: TextStyle(color: onBg.withOpacity(0.60)),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.call, color: Colors.greenAccent),
            onPressed: () {
              // Hook up to dialer page or native call; placeholder for now
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Gọi ${c.phone}')));
            },
          ),
          onTap: () {},
        );
      },
    );
  }
}
