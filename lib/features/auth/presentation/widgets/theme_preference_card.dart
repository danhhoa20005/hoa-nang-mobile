import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/theme/theme_bloc.dart';
import '../../../../app/theme/theme_event.dart';
import '../../../../app/theme/theme_state.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_section_card.dart';

/// Thẻ tùy chỉnh chế độ Giao diện Sáng/Tối/Tự động và Cỡ chữ lớn trợ năng.
class ThemePreferenceCard extends StatelessWidget {
  const ThemePreferenceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return AppSectionCard(
          title: 'Trải nghiệm hiển thị & Trợ năng',
          icon: Icons.palette_outlined,
          children: [
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_outlined, size: 18),
                    label: Text('Tự động'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined, size: 18),
                    label: Text('Sáng'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined, size: 18),
                    label: Text('Tối'),
                  ),
                ],
                selected: <ThemeMode>{themeState.themeMode},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    context.read<ThemeBloc>().add(
                      ThemeModeChanged(selection.first),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.format_size_rounded),
              title: const Text('Chế độ chữ lớn dễ đọc'),
              subtitle: const Text(
                'Tăng kích thước văn bản 12% trên toàn ứng dụng',
              ),
              value: themeState.largeTextEnabled,
              onChanged: (enabled) {
                context.read<ThemeBloc>().add(
                  LargeTextToggled(enabled: enabled),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
