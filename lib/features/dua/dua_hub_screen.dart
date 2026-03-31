import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/models/dua_model.dart';
import 'package:qibla/providers/dua_provider.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';
import 'package:go_router/go_router.dart';

class DuaHubScreen extends ConsumerStatefulWidget {
  const DuaHubScreen({super.key});

  @override
  ConsumerState<DuaHubScreen> createState() => _DuaHubScreenState();
}

class _DuaHubScreenState extends ConsumerState<DuaHubScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<DuaCategory> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(duaProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hisnul Muslim',
                      style: TextStyle(
                        color: context.colors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: NeuContainer(
                shape: NeuShape.concave,
                borderRadius: 16,
                depth: 3,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: context.colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search supplications...',
                    hintStyle: TextStyle(color: context.colors.textDimmed),
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: context.colors.textSecondary),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchResults = ref.read(duaProvider.notifier).search(val);
                    });
                  },
                ),
              ),
            ),
            Expanded(
              child: asyncData.when(
                data: (categories) {
                  final list = _searchController.text.isNotEmpty ? _searchResults : categories;
                  if (list.isEmpty) {
                    return Center(
                      child: Text('No Duas found', style: TextStyle(color: context.colors.textDimmed)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final category = list[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: GestureDetector(
                          onTap: () {
                            // Navigate to detail
                            context.push('/dua/${category.id}', extra: category);
                          },
                          child: NeuContainer(
                            shape: NeuShape.flat,
                            borderRadius: 16,
                            depth: 4,
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: context.colors.accentPrimary.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.menu_book_rounded, color: context.colors.accentPrimary),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category.category,
                                        style: TextStyle(
                                          color: context.colors.textPrimary,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${category.duas.length} prayers',
                                        style: TextStyle(
                                          color: context.colors.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right, color: context.colors.textDimmed),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('Error loading library: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
