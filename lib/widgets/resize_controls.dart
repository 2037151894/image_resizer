import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/preset_size.dart';

/// 图片尺寸与质量调整控制面板
class ResizeControls extends StatelessWidget {
  final int originalWidth;
  final int originalHeight;
  final int targetWidth;
  final int targetHeight;
  final int quality;
  final bool keepAspectRatio;
  final ValueChanged<int> onWidthChanged;
  final ValueChanged<int> onHeightChanged;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<bool> onAspectRatioChanged;
  final ValueChanged<PresetSize> onApplyPreset;

  const ResizeControls({
    super.key,
    required this.originalWidth,
    required this.originalHeight,
    required this.targetWidth,
    required this.targetHeight,
    required this.quality,
    required this.keepAspectRatio,
    required this.onWidthChanged,
    required this.onHeightChanged,
    required this.onQualityChanged,
    required this.onAspectRatioChanged,
    required this.onApplyPreset,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '原图尺寸：${originalWidth} x $originalHeight',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),

            // 保持宽高比开关
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('保持宽高比例'),
              subtitle: const Text('开启后修改一边另一边自动联动'),
              value: keepAspectRatio,
              onChanged: onAspectRatioChanged,
            ),
            const SizedBox(height: 8),

            // 宽高输入
            Row(
              children: [
                Expanded(
                  child: _SizeField(
                    label: '宽度 (px)',
                    value: targetWidth,
                    onChanged: onWidthChanged,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SizeField(
                    label: '高度 (px)',
                    value: targetHeight,
                    onChanged: onHeightChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 等比缩放快捷
            Text('快速缩放', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [50, 75, 100, 150, 200, 300].map((pct) {
                return ActionChip(
                  label: Text('${pct}%'),
                  onPressed: () {
                    onWidthChanged((originalWidth * pct / 100).round());
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 输出质量
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('输出质量', style: Theme.of(context).textTheme.titleSmall),
                Text('$quality%', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            Slider(
              value: quality.toDouble(),
              min: 10,
              max: 100,
              divisions: 18,
              label: '$quality%',
              onChanged: (v) => onQualityChanged(v.round()),
            ),
            const SizedBox(height: 16),

            // 预设尺寸
            Text('预设常用尺寸', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kPresetSizes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final p = kPresetSizes[i];
                  return ActionChip(
                    label: Text('${p.name}\n${p.width}x${p.height}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11)),
                    onPressed: () => onApplyPreset(p),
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

/// 宽高输入框
class _SizeField extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _SizeField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value.toString(),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (v) {
        final parsed = int.tryParse(v);
        if (parsed != null && parsed > 0) onChanged(parsed);
      },
    );
  }
}
