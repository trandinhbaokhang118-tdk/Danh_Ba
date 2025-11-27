import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/supabase_contact_repository.dart';
import '../domain/contact_entity.dart';
import 'contact_detail_page.dart';
import 'contact_form_page.dart';

/// Helper to generate consistent avatar color based on name
Color _getAvatarColor(String name) {
  if (name.isEmpty) return Colors.grey;

  final colors = [
    const Color(0xFF1E88E5), // Blue
    const Color(0xFF43A047), // Green
    const Color(0xFFE53935), // Red
    const Color(0xFFFB8C00), // Orange
    const Color(0xFF8E24AA), // Purple
    const Color(0xFF00ACC1), // Cyan
    const Color(0xFFD81B60), // Pink
    const Color(0xFF6D4C41), // Brown
    const Color(0xFF546E7A), // Blue Grey
    const Color(0xFF7CB342), // Light Green
    const Color(0xFFF4511E), // Deep Orange
    const Color(0xFF5E35B1), // Deep Purple
  ];

  // Use first character's code to pick consistent color
  final code = name.codeUnitAt(0);
  return colors[code % colors.length];
}

class ContactListView extends StatefulWidget {
  final String? searchText;
  const ContactListView({super.key, this.searchText});
  @override
  State<ContactListView> createState() => _ContactListViewState();
}

enum _ListStatus { initial, loading, loaded, error, empty }

class _ContactListViewState extends State<ContactListView> {
  late final SupabaseContactRepository _repo;
  final _controller = ScrollController();
  final List<ContactEntity> _contacts = [];
  bool _end = false;
  String _search = '';
  _ListStatus _status = _ListStatus.initial;
  String? _error;
  Timer? _debounce;
  RealtimeChannel? _channel;
  bool _selectionMode = false;
  final Set<String> _selectedIds = <String>{};
  final Map<String, GlobalKey> _headerKeys = {}; // track headers for quick jump
  bool _showAlphabetIndex = true;
  Timer? _indexHideTimer;

  @override
  void initState() {
    super.initState();
    _repo = SupabaseContactRepository(Supabase.instance.client);
    if (widget.searchText != null && widget.searchText!.isNotEmpty) {
      _search = widget.searchText!.trim();
    }
    _fetch();
    _subscribeRealtime();
    _controller.addListener(() {
      if (_controller.position.pixels >=
              _controller.position.maxScrollExtent - 200 &&
          _status != _ListStatus.loading &&
          !_end) {
        _fetch();
      }
    });
  }

  void _subscribeRealtime() {
    final client = Supabase.instance.client;
    _channel = client.channel('public:contacts')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'contacts',
        callback: (payload) {
          final entity = SupabaseContactRepository.fromMap(payload.newRecord);
          setState(() {
            _contacts.insert(0, entity);
            _status = _ListStatus.loaded;
          });
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'contacts',
        callback: (payload) {
          final entity = SupabaseContactRepository.fromMap(payload.newRecord);
          final idx = _contacts.indexWhere((e) => e.id == entity.id);
          if (idx != -1) setState(() => _contacts[idx] = entity);
        },
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'contacts',
        callback: (payload) {
          final id = payload.oldRecord['id'] as String?;
          if (id == null) return;
          setState(() => _contacts.removeWhere((e) => e.id == id));
        },
      )
      ..subscribe();
  }

  Future<void> _fetch({bool reset = false}) async {
    if (_status == _ListStatus.loading) return;
    setState(() {
      _status = _ListStatus.loading;
      if (reset) {
        _contacts.clear();
        _end = false;
      }
    });
    try {
      final data = await _repo.list(
        limit: 30,
        offset: _contacts.length,
        search: _search.isEmpty ? null : _search,
      );
      if (data.isEmpty && _contacts.isEmpty) {
        _end = true;
        setState(() => _status = _ListStatus.empty);
      } else {
        if (data.isEmpty) _end = true;
        _contacts.addAll(data);
        setState(() => _status = _ListStatus.loaded);
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _status = _ListStatus.error;
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _channel?.unsubscribe();
    _indexHideTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ContactListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchText != oldWidget.searchText) {
      _debounce?.cancel();
      _search = widget.searchText?.trim() ?? '';
      _fetch(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showInternalSearch = widget.searchText == null;
    final activeSearch = _search.trim();
    // Build search bar widget
    Widget buildSearchBar() => showInternalSearch
        ? Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.08),
                  Theme.of(context).colorScheme.secondary.withOpacity(0.06),
                ],
              ),
            ),
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                prefixIcon: const Icon(Icons.search),
                hintText: 'Tìm kiếm liên hệ...',
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() => _search = '');
                          _fetch(reset: true);
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  _search = v.trim();
                  _fetch(reset: true);
                });
              },
            ),
          )
        : const SizedBox.shrink();

    Widget buildEmpty() => ListView(
      controller: _controller,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      children: [
        const SizedBox(height: 40),
        Icon(
          Icons.contacts,
          size: 96,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.30),
        ),
        const SizedBox(height: 24),
        Text(
          'Danh bạ trống',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          'Hãy thêm liên hệ đầu tiên để bắt đầu quản lý hiệu quả.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        Center(
          child: ElevatedButton.icon(
            onPressed: () async {
              final created = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactFormPage()),
              );
              if (created == true) _fetch(reset: true);
            },
            icon: const Icon(Icons.add),
            label: const Text('Thêm liên hệ'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
          ),
        ),
      ],
    );

    Widget buildLoading() => ListView.builder(
      controller: _controller,
      itemCount: 8,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      itemBuilder: (context, index) => _SkeletonRow(index: index),
    );

    // Group contacts for sticky headers
    final Map<String, List<ContactEntity>> grouped = {};
    if (_status == _ListStatus.loaded) {
      for (final c in _contacts) {
        final letter = c.name.isNotEmpty ? c.name[0].toUpperCase() : '#';
        grouped.putIfAbsent(letter, () => []).add(c);
      }
    }
    final sortedLetters = grouped.keys.toList()..sort();

    Widget buildLoaded() => CustomScrollView(
      controller: _controller,
      slivers: [
        SliverToBoxAdapter(child: buildSearchBar()),
        for (final letter in sortedLetters) ...[
          SliverPersistentHeader(
            pinned: true,
            delegate: _HeaderDelegate(
              letter: letter,
              height: 28,
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withOpacity(0.95),
              key: _headerKeys.putIfAbsent(letter, () => GlobalKey()),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((ctx, index) {
              final c = grouped[letter]![index];
              final globalIndex = _contacts.indexOf(c);
              return _buildContactCard(c, globalIndex, activeSearch);
            }, childCount: grouped[letter]!.length),
          ),
        ],
        if (!_end)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: OutlinedButton.icon(
                  onPressed: _fetch,
                  icon: const Icon(Icons.more_horiz),
                  label: const Text('Tải thêm'),
                ),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );

    Widget mainBody() {
      switch (_status) {
        case _ListStatus.initial:
        case _ListStatus.loading:
          return Column(
            children: [
              buildSearchBar(),
              Expanded(child: buildLoading()),
            ],
          );
        case _ListStatus.error:
          return Column(
            children: [
              buildSearchBar(),
              Expanded(child: buildLoading()),
            ],
          );
        case _ListStatus.empty:
          return Column(
            children: [
              buildSearchBar(),
              Expanded(child: buildEmpty()),
            ],
          );
        case _ListStatus.loaded:
          return buildLoaded();
      }
    }

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () async => _fetch(reset: true),
          child: mainBody(),
        ),
        if (_selectionMode)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 14,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                      color: Colors.black.withOpacity(0.08),
                    ),
                  ],
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.30),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${_selectedIds.length} mục đã chọn',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Đánh dấu ưa thích',
                      icon: const Icon(Icons.star),
                      onPressed: () async {
                        final futures = <Future>[];
                        for (final id in _selectedIds) {
                          final idx = _contacts.indexWhere((e) => e.id == id);
                          if (idx != -1 && !_contacts[idx].favorite) {
                            futures.add(_repo.toggleFavorite(id, true));
                            _contacts[idx] = _contacts[idx].copyWith(
                              favorite: true,
                            );
                          }
                        }
                        await Future.wait(futures);
                        if (mounted) setState(() {});
                      },
                    ),
                    IconButton(
                      tooltip: 'Khẩn cấp',
                      icon: const Icon(Icons.warning_amber_rounded),
                      onPressed: () async {
                        final futures = <Future>[];
                        for (final id in _selectedIds) {
                          final idx = _contacts.indexWhere((e) => e.id == id);
                          if (idx != -1 && !_contacts[idx].emergency) {
                            futures.add(_repo.toggleEmergency(id, true));
                            _contacts[idx] = _contacts[idx].copyWith(
                              emergency: true,
                            );
                          }
                        }
                        await Future.wait(futures);
                        if (mounted) setState(() {});
                      },
                    ),
                    IconButton(
                      tooltip: 'Chặn',
                      icon: const Icon(Icons.block),
                      onPressed: () async {
                        final futures = <Future>[];
                        for (final id in _selectedIds) {
                          final idx = _contacts.indexWhere((e) => e.id == id);
                          if (idx != -1 && !_contacts[idx].blocked) {
                            futures.add(_repo.toggleBlocked(id, true));
                            _contacts[idx] = _contacts[idx].copyWith(
                              blocked: true,
                            );
                          }
                        }
                        await Future.wait(futures);
                        if (mounted) setState(() {});
                      },
                    ),
                    IconButton(
                      tooltip: 'Xoá',
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Xoá các mục đã chọn'),
                            content: Text(
                              'Bạn có chắc muốn xoá ${_selectedIds.length} liên hệ?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Huỷ'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Xoá',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          final futures = <Future>[];
                          for (final id in _selectedIds) {
                            futures.add(_repo.markDeleted(id));
                          }
                          await Future.wait(futures);
                          _contacts.removeWhere(
                            (e) => _selectedIds.contains(e.id),
                          );
                          _selectedIds.clear();
                          if (mounted) setState(() => _selectionMode = false);
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Thoát chế độ chọn',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() {
                        _selectionMode = false;
                        _selectedIds.clear();
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_status == _ListStatus.error)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.redAccent.withOpacity(0.90),
                  child: ListTile(
                    leading: const Icon(
                      Icons.error_outline,
                      color: Colors.white,
                    ),
                    title: Text(
                      _error ?? 'Lỗi không xác định',
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: TextButton(
                      onPressed: () => _fetch(reset: true),
                      child: const Text(
                        'Thử lại',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (_status == _ListStatus.loaded && _showAlphabetIndex)
          Positioned(
            top: 80,
            right: 4,
            bottom: 80,
            child: IgnorePointer(
              ignoring: !_showAlphabetIndex,
              child: _buildAlphabetIndex(sortedLetters),
            ),
          ),
      ],
    );
  }

  Widget _buildTitle(ContactEntity c, String search) {
    if (search.isEmpty) {
      return Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600));
    }
    final lowerName = c.name.toLowerCase();
    final lowerSearch = search.toLowerCase();
    final idx = lowerName.indexOf(lowerSearch);
    if (idx == -1) {
      return Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600));
    }
    final before = c.name.substring(0, idx);
    final match = c.name.substring(idx, idx + search.length);
    final after = c.name.substring(idx + search.length);
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black87,
        ),
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          TextSpan(
            text: match,
            style: const TextStyle(
              backgroundColor: Color(0xFFFFF3CD),
              color: Colors.black,
            ),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }

  Widget _buildContactCard(ContactEntity c, int i, String activeSearch) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 10),
          child: child,
        ),
      ),
      child: Dismissible(
        key: ValueKey('contact-${c.id}'),
        background: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: const Icon(Icons.star, color: Colors.amber),
        ),
        secondaryBackground: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.18),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: const Icon(Icons.delete, color: Colors.red),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            await _repo.toggleFavorite(c.id, !c.favorite);
            setState(() => _contacts[i] = c.copyWith(favorite: !c.favorite));
            return false;
          } else {
            final ok = await showDialog<bool>(
              context: context,
              builder: (dCtx) => AlertDialog(
                title: const Text('Xoá liên hệ'),
                content: Text('Bạn có chắc muốn xoá "${c.name}"?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dCtx, false),
                    child: const Text('Huỷ'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dCtx, true),
                    child: const Text(
                      'Xoá',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
            if (ok == true) {
              await _repo.markDeleted(c.id);
              return true;
            }
            return false;
          }
        },
        child: GestureDetector(
          onLongPress: () {
            setState(() {
              _selectionMode = true;
              _selectedIds.add(c.id);
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(
                width: _selectedIds.contains(c.id) ? 2.0 : 0.5,
                color: _selectedIds.contains(c.id)
                    ? Theme.of(context).colorScheme.primary
                    : c.favorite
                    ? Colors.amber.withOpacity(0.7)
                    : c.emergency
                    ? Colors.orange.withOpacity(0.7)
                    : c.blocked
                    ? Colors.redAccent.withOpacity(0.7)
                    : Theme.of(
                        context,
                      ).colorScheme.outlineVariant.withOpacity(0.3),
              ),
              boxShadow: [
                BoxShadow(
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                  color: Colors.black.withOpacity(0.03),
                ),
              ],
            ),
            child: Stack(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  visualDensity: VisualDensity.compact,
                  leading: Hero(
                    tag: 'avatar-${c.id}',
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: c.avatarUrl != null
                          ? Colors.transparent
                          : _getAvatarColor(c.name),
                      backgroundImage: c.avatarUrl != null
                          ? NetworkImage(c.avatarUrl!)
                          : null,
                      child: c.avatarUrl == null
                          ? Text(
                              c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ),
                  title: _buildTitle(c, activeSearch),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            c.phone ?? c.email ?? '',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (c.emergency)
                          _MiniTag(label: 'KHẨN', color: Colors.orange),
                        if (c.blocked)
                          _MiniTag(label: 'CHẶN', color: Colors.redAccent),
                      ],
                    ),
                  ),
                  trailing: !_selectionMode
                      ? IconButton(
                          tooltip: c.favorite
                              ? 'Bỏ ưa thích'
                              : 'Đánh dấu ưa thích',
                          icon: Icon(
                            c.favorite ? Icons.star : Icons.star_border,
                            color: c.favorite ? Colors.amber : null,
                          ),
                          onPressed: () async {
                            await _repo.toggleFavorite(c.id, !c.favorite);
                            setState(
                              () => _contacts[i] = c.copyWith(
                                favorite: !c.favorite,
                              ),
                            );
                          },
                        )
                      : Checkbox(
                          value: _selectedIds.contains(c.id),
                          onChanged: (val) {
                            setState(() {
                              if (val == true) {
                                _selectedIds.add(c.id);
                              } else {
                                _selectedIds.remove(c.id);
                                if (_selectedIds.isEmpty)
                                  _selectionMode = false;
                              }
                            });
                          },
                        ),
                  onTap: () async {
                    if (_selectionMode) {
                      setState(() {
                        if (_selectedIds.contains(c.id)) {
                          _selectedIds.remove(c.id);
                          if (_selectedIds.isEmpty) _selectionMode = false;
                        } else {
                          _selectedIds.add(c.id);
                        }
                      });
                      return;
                    }
                    final updated = await Navigator.push<ContactEntity>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ContactDetailPage(contact: c),
                      ),
                    );
                    if (updated != null) {
                      final idx = _contacts.indexWhere(
                        (e) => e.id == updated.id,
                      );
                      if (idx != -1) setState(() => _contacts[idx] = updated);
                    }
                  },
                ),
                if (_selectedIds.contains(c.id))
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: 0.15,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_selectedIds.contains(c.id))
                  Positioned(
                    top: 4,
                    left: 4,
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAlphabetIndex(List<String> letters) {
    final allLetters = <String>[...letters];
    return GestureDetector(
      onPanStart: (_) => _restartIndexTimer(),
      onPanUpdate: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        final local = box.globalToLocal(details.globalPosition);
        final itemHeight = 14.0; // Reduced from 18
        final index = (local.dy ~/ itemHeight).clamp(0, allLetters.length - 1);
        if (index >= 0 && index < allLetters.length) {
          _scrollToLetter(allLetters[index]);
        }
      },
      onTapDown: (d) {
        _restartIndexTimer();
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        final local = box.globalToLocal(d.globalPosition);
        final itemHeight = 14.0; // Reduced from 18
        final index = (local.dy ~/ itemHeight).clamp(0, allLetters.length - 1);
        _scrollToLetter(allLetters[index]);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.90),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              spreadRadius: 1,
              color: Colors.black.withOpacity(0.08),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final l in allLetters)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Text(
                  l,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                    height: 1.2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _scrollToLetter(String letter) {
    final key = _headerKeys[letter];
    if (key == null) return;
    final ctx = key.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return;
    final offset = box.localToGlobal(
      Offset.zero,
      ancestor: context.findRenderObject(),
    );
    final currentScroll = _controller.offset;
    final targetScroll = currentScroll + offset.dy - 80;
    _controller.animateTo(
      targetScroll.clamp(0.0, _controller.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _restartIndexTimer() {
    _indexHideTimer?.cancel();
    _showAlphabetIndex = true;
    _indexHideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showAlphabetIndex = false);
    });
    if (mounted) setState(() {});
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  final String letter;
  final double height;
  final Color color;
  final GlobalKey? key;
  _HeaderDelegate({
    required this.letter,
    required this.height,
    required this.color,
    this.key,
  });
  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      key: key,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.08),
            width: 0.5,
          ),
        ),
      ),
      child: Text(
        letter,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HeaderDelegate oldDelegate) =>
      oldDelegate.letter != letter ||
      oldDelegate.height != height ||
      oldDelegate.color != color;
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color color;
  const _MiniTag({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SkeletonRow extends StatelessWidget {
  final int index;
  const _SkeletonRow({required this.index});
  @override
  Widget build(BuildContext context) => _AnimatedSkeleton(key: ValueKey(index));
}

class _AnimatedSkeleton extends StatefulWidget {
  const _AnimatedSkeleton({super.key});
  @override
  State<_AnimatedSkeleton> createState() => _AnimatedSkeletonState();
}

class _AnimatedSkeletonState extends State<_AnimatedSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.onBackground.withOpacity(0.05);
    final highlight = Theme.of(
      context,
    ).colorScheme.onBackground.withOpacity(0.12);
    Color shimmer(double phase) {
      final v = (math.sin((_anim.value + phase) * math.pi * 2) + 1) / 2;
      return Color.lerp(base, highlight, v)!;
    }

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: shimmer(0.0),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: shimmer(0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 14,
                    width: MediaQuery.of(context).size.width * 0.4,
                    decoration: BoxDecoration(
                      color: shimmer(0.55),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: shimmer(0.85),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
