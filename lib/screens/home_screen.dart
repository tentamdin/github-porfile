import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/user_provider.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/line_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _username = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _username.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final loaded = await context.read<UserProvider>().loadProfile(
      _username.text,
    );
    if (!mounted) return;
    if (loaded) {
      _focus.unfocus();
      Navigator.pushNamed(context, AppRoutes.userDetails);
    } else {
      _focus.requestFocus();
    }
  }

  void _setUsername(String value) {
    _username.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    context.read<UserProvider>().clearError();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final provider = context.watch<UserProvider>();
    final insets = MediaQuery.paddingOf(context);
    final remaining = provider.rate?.remaining;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24 + insets.left,
                  math.max(84, insets.top + 24),
                  24 + insets.right,
                  math.max(28, insets.bottom + 8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Look up\na developer',
                        style: textStyle(
                          44,
                          46,
                          c.ink,
                          weight: FontWeight.w600,
                          tracking: -0.04,
                        ),
                      ),
                    ),
                    const SizedBox(height: 56),
                    _UsernameField(
                      controller: _username,
                      focusNode: _focus,
                      error: provider.error,
                      enabled: !provider.isLoading,
                      onChanged: (_) => provider.clearError(),
                      onClear: () {
                        _setUsername('');
                        _focus.requestFocus();
                      },
                      onSubmitted: _submit,
                    ),
                    const SizedBox(height: 24),
                    _ViewProfileButton(
                      isLoading: provider.isLoading,
                      onPressed: _submit,
                    ),
                    if (provider.recent.isNotEmpty) ...[
                      const SizedBox(height: 52),
                      Semantics(
                        header: true,
                        child: Text(
                          'Recent',
                          style: textStyle(14, 20, c.muted),
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final name in provider.recent)
                        _RecentRow(
                          name: name,
                          onTap: provider.isLoading
                              ? null
                              : () => _setUsername(name),
                        ),
                    ],
                    const Spacer(),
                    if (remaining != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Text(
                          '$remaining GitHub '
                          '${remaining == 1 ? 'request' : 'requests'} '
                          'left this hour',
                          style: textStyle(13, 18, c.faint),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UsernameField extends StatelessWidget {
  const _UsernameField({
    required this.controller,
    required this.focusNode,
    required this.error,
    required this.enabled,
    required this.onChanged,
    required this.onClear,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? error;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The field carries the same label for screen readers.
        ExcludeSemantics(
          child: GestureDetector(
            onTap: focusNode.requestFocus,
            child: Text('GitHub username', style: textStyle(14, 20, c.muted)),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: error == null ? c.ink : c.error,
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Semantics(
                    label: 'GitHub username',
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      readOnly: !enabled,
                      onChanged: onChanged,
                      onSubmitted: (_) => onSubmitted(),
                      // Keep the keyboard until the lookup has an answer.
                      onEditingComplete: () {},
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.none,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.go,
                      style: textStyle(24, 32, c.ink, tracking: -0.02),
                      decoration: InputDecoration(
                        hintText: 'e.g. tentamdin',
                        hintStyle: textStyle(24, 32, c.faint, tracking: -0.02),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (value.text.isEmpty || !enabled) {
                    return const SizedBox(width: 44, height: 44);
                  }
                  return Transform.translate(
                    offset: const Offset(12, 0),
                    child: IconButton(
                      tooltip: 'Clear username',
                      onPressed: onClear,
                      icon: LineIcon(
                        LineIcons.close,
                        size: 18,
                        color: c.muted,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: Text(error!, style: textStyle(15, 21, c.error)),
            ),
          ),
      ],
    );
  }
}

class _ViewProfileButton extends StatelessWidget {
  const _ViewProfileButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        disabledBackgroundColor: c.ink,
        disabledForegroundColor: c.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Geist',
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.paper,
                semanticsLabel: 'Loading profile',
              ),
            )
          : const Text('View profile'),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.name, required this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      button: true,
      hint: 'Fills in the username',
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle(17, 24, c.ink),
                ),
              ),
              const SizedBox(width: 16),
              LineIcon(LineIcons.fillIn, size: 16, color: c.faint),
            ],
          ),
        ),
      ),
    );
  }
}
