import 'package:flutter/material.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/models/dua_model.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';
import 'package:go_router/go_router.dart';

class DuaDetailScreen extends StatefulWidget {
  final DuaCategory category;
  
  const DuaDetailScreen({super.key, required this.category});

  @override
  State<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends State<DuaDetailScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.colors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.category.category,
          style: TextStyle(color: context.colors.textPrimary, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_currentIndex + 1} / ${widget.category.duas.length}',
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemCount: widget.category.duas.length,
              itemBuilder: (context, index) {
                final dua = widget.category.duas[index];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  child: NeuContainer(
                    shape: NeuShape.raised,
                    borderRadius: 24,
                    depth: 6,
                    padding: const EdgeInsets.all(24),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            dua.arabic,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              color: context.colors.textPrimary,
                              fontSize: 28,
                              height: 1.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'Transliteration',
                            style: TextStyle(
                              color: context.colors.accentPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dua.transliteration,
                            style: TextStyle(
                              color: context.colors.textSecondary,
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Translation',
                            style: TextStyle(
                              color: context.colors.accentPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dua.translation,
                            style: TextStyle(
                              color: context.colors.textPrimary,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Divider(color: context.colors.glassBorder),
                          const SizedBox(height: 16),
                          Text(
                            dua.reference,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.colors.textDimmed,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 40, left: 30, right: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavBtn(Icons.arrow_back_ios_new, () {
                  if (_currentIndex > 0) {
                    _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  }
                }, _currentIndex > 0),
                _buildNavBtn(Icons.arrow_forward_ios, () {
                  if (_currentIndex < widget.category.duas.length - 1) {
                    _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  }
                }, _currentIndex < widget.category.duas.length - 1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavBtn(IconData icon, VoidCallback onTap, bool enabled) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: NeuContainer(
        shape: enabled ? NeuShape.raised : NeuShape.pressed,
        borderRadius: 16,
        depth: enabled ? 4 : 1,
        padding: const EdgeInsets.all(16),
        color: enabled ? null : context.colors.surfaceLight,
        child: Icon(icon, color: enabled ? context.colors.accentPrimary : context.colors.textDimmed),
      ),
    );
  }
}
