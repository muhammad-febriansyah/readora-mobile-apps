import 'dart:math';

import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import 'app_language_button.dart';
import 'app_logo.dart';

/// A photo behind a white sheet, shared by every sign-in page. The photo stays
/// in place while the sheet scrolls over it.
///
/// Photo by Declan Sun on Unsplash, used under the Unsplash License:
/// https://unsplash.com/photos/a-row-of-bookshelves-filled-with-lots-of-books-aon-6I6Y6uQ
class AppAuthLayout extends StatelessWidget {
  const AppAuthLayout({super.key, required this.title, required this.description, required this.child});

  static const _photo = 'assets/images/auth_library.webp';

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final statusBar = MediaQuery.viewPaddingOf(context).top;
    final photoHeight = (MediaQuery.sizeOf(context).height * 0.24).clamp(130.0, 280.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.card,
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: photoHeight + AppRadius.xl,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                // Keeps the status bar readable on a bright photo.
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Color(0x80000000), Color(0x00000000)],
                  ),
                ),
                child: Image.asset(_photo, fit: BoxFit.cover, excludeFromSemantics: true),
              ),
            ),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final spacer = photoHeight - statusBar;

                  return SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      children: [
                        SizedBox(
                          height: spacer,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (Navigator.of(context).canPop())
                                  BackButton(
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppColors.card,
                                      foregroundColor: AppColors.foreground,
                                      minimumSize: const Size.square(48),
                                    ),
                                  ),
                                const Spacer(),
                                const AppLanguageButton(background: AppColors.card),
                              ],
                            ),
                          ),
                        ),
                        Material(
                          color: AppColors.card,
                          borderRadius: AppRadius.xlTop,
                          child: SafeArea(
                            top: false,
                            child: Container(
                              width: double.infinity,
                              alignment: Alignment.topCenter,
                              constraints: BoxConstraints(
                                minHeight: max(
                                  0,
                                  constraints.maxHeight - spacer - MediaQuery.viewPaddingOf(context).bottom,
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 448),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const Center(child: AppLogo()),
                                    const SizedBox(height: 12),
                                    Semantics(
                                      header: true,
                                      child: Text(
                                        title,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          textStyle: text.headlineSmall,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      description,
                                      textAlign: TextAlign.center,
                                      style: text.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                                    ),
                                    const SizedBox(height: 20),
                                    child,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The line with a word in the middle, such as ATAU.
class AppDividerLabel extends StatelessWidget {
  const AppDividerLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        const Expanded(child: Divider(height: 1, color: AppColors.border)),
        Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.mutedForeground)),
        const Expanded(child: Divider(height: 1, color: AppColors.border)),
      ],
    );
  }
}

/// A text link inside a page. The 48px height keeps it easy to tap.
class AppTextLink extends StatelessWidget {
  const AppTextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  textStyle: Theme.of(context).textTheme.bodyMedium,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.border,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
