import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';
import '../Services/firebase_auth_service_stub.dart'
    if (dart.library.io) '../Services/firebase_auth_service.dart';
import 'them_lien_he.dart';

class BanPhimPage extends StatefulWidget {
  const BanPhimPage({super.key});

  @override
  State<BanPhimPage> createState() => _BanPhimPageState();
}

class _BanPhimPageState extends State<BanPhimPage> {
  String enteredNumber = '';
  FirebaseFirestore? _firestore; // chỉ khởi tạo ngoài Web
  final FirebaseAuthService _auth = FirebaseAuthService();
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
    if (!kIsWeb) {
      _firestore = FirebaseFirestore.instance;
      _auth.authStateChanges.listen((user) {
        if (user == null) {
          // User logged out or not logged in
        }
      });
    }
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
      if (kIsWeb) {
        // Web không thể mở app gọi điện qua url scheme theo cách native.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gọi điện không hỗ trợ trên Web')),
          );
        }
        return;
      }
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
      if (kIsWeb) {
        // Nếu Web chưa cấu hình Firebase đúng cách, tránh gọi Firestore để khỏi crash.
        // Bạn có thể bật nhánh này sau khi thêm firebase_options.dart và gọi initializeApp(options:...).
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chưa cấu hình Firebase Web')),
          );
        }
        return;
      }
      var user = _auth.currentUser;
      if (user == null) {
        user = await _auth.signInAnonymously();
        if (user == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Không thể đăng nhập để lưu liên lạc.'),
              ),
            );
          }
          return;
        }
      }

      await _firestore!.collection('contacts').add({
        'userId': user.uid,
        'phoneNumber': enteredNumber,
        'createdAt': FieldValue.serverTimestamp(),
      });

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
        ).showSnackBar(SnackBar(content: Text('Lỗi khi lưu: $e')));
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
                    builder: (_) => ThemLienHePage(initialPhone: enteredNumber),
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
