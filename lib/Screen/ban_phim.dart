import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:danhba/features/contacts/presentation/contact_form_page.dart';

class BanPhimPage extends StatefulWidget {
  const BanPhimPage({super.key});

  @override
  State<BanPhimPage> createState() => _BanPhimPageState();
}

class _BanPhimPageState extends State<BanPhimPage> {
  String enteredNumber = '';
  // Firebase removed
  final List<String> _keys = const [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '*',
    '0',
    '#',
  ];

  @override
  void initState() {
    super.initState();
  }

  void onNumberPressed(String number) {
    setState(() {
      enteredNumber += number;
    });
  }

  void onDeletePressed() {
    setState(() {
      if (enteredNumber.isNotEmpty) {
        enteredNumber = enteredNumber.substring(0, enteredNumber.length - 1);
      }
    });
  }

  Future<void> onCallPressed() async {
    if (enteredNumber.isNotEmpty) {
      final Uri url = Uri(scheme: 'tel', path: enteredNumber);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Không thể gọi')));
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng nhập số điện thoại')),
        );
      }
    }
  }

  Future<void> onAddContactPressed() async {
    if (enteredNumber.isEmpty) return;

    try {
      // Lưu nội bộ tạm thời (không cloud)
      setState(() {
        enteredNumber = '';
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã lưu vào danh bạ')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi khi lưu số: $e')));
      }
    }
  }

  Widget _buildKey(String label, double diameter) {
    final theme = Theme.of(context);
    return Center(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            shape: const CircleBorder(),
            side: BorderSide(
              color: theme.colorScheme.onBackground.withOpacity(0.30),
              width: 1.2,
            ),
            padding: EdgeInsets.all(diameter * 0.22),
            foregroundColor: theme.colorScheme.onBackground,
            backgroundColor: theme.brightness == Brightness.dark
                ? const Color(0xFF1E1E1E)
                : theme.colorScheme.surface,
          ),
          onPressed: () => onNumberPressed(label),
          child: FittedBox(
            child: Text(
              label,
              style: TextStyle(
                fontSize: diameter * 0.42, // scales with diameter
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onBackground,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bàn phím'),
        actions: [
          if (enteredNumber.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.person_add),
              tooltip: 'Thêm vào danh bạ',
              onPressed: () async {
                final added = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ContactFormPage(initialPhone: enteredNumber),
                  ),
                );
                if (!context.mounted) return;
                if (added == true) {
                  setState(() => enteredNumber = '');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã thêm vào danh bạ')),
                  );
                }
              },
            ),
        ],
      ),
      // scaffold background via theme
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              enteredNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 36,
                color: Theme.of(context).colorScheme.onBackground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            // Cụm phím gọn giữa màn hình cùng kích thước với nút gọi
            LayoutBuilder(
              builder: (context, constraints) {
                const double desired = 72; // kích thước chuẩn
                const double spacing = 12; // khoảng cách giữa các phím
                final double maxClusterWidth = desired * 3 + spacing * 2;
                final double available = constraints.maxWidth;
                double buttonSize = desired;
                if (available < maxClusterWidth) {
                  // Thu nhỏ đều để vừa màn hình nhỏ
                  buttonSize = (available - spacing * 2) / 3;
                }
                // Call button cũng cùng size
                final scheme = Theme.of(context).colorScheme;

                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: buttonSize * 3 + spacing * 2,
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _keys.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: spacing,
                                mainAxisSpacing: spacing,
                              ),
                          itemBuilder: (ctx, i) =>
                              _buildKey(_keys[i], buttonSize),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (enteredNumber.isNotEmpty)
                            Container(
                              width: buttonSize,
                              height: buttonSize,
                              margin: EdgeInsets.only(right: spacing * 1.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: scheme.onBackground.withOpacity(0.06),
                              ),
                              child: IconButton(
                                tooltip: 'Xoá',
                                icon: Icon(
                                  Icons.backspace,
                                  size: buttonSize * 0.40,
                                  color: scheme.onBackground.withOpacity(0.85),
                                ),
                                onPressed: onDeletePressed,
                              ),
                            ),
                          SizedBox(
                            width: buttonSize,
                            height: buttonSize,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shape: const CircleBorder(),
                                padding: EdgeInsets.zero,
                                backgroundColor: Colors.green,
                              ),
                              onPressed: onCallPressed,
                              child: Icon(
                                Icons.call,
                                color: Colors.white,
                                size: buttonSize * 0.42,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
