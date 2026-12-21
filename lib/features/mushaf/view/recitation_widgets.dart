import 'package:flutter/material.dart';

import '../../../core/data/quran_repository.dart';
import '../../../core/data/reciters.dart';
import '../../../core/state/recitation_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';

class RecitationPlayerBar extends StatelessWidget {
  const RecitationPlayerBar({super.key, required this.controller});

  final RecitationController controller;

  void _cycleRepeat() {
    const options = RecitationController.repeatOptions;
    final next = options[(options.indexOf(controller.repeat) + 1) % options.length];
    controller.setRepeat(next);
  }

  @override
  Widget build(BuildContext context) {
    final current = controller.current;
    final title = current == null
        ? ''
        : '${QuranRepository.surahName(current.surah)} • آية ${arNum(current.verse)}';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'إيقاف',
            onPressed: controller.stop,
            icon: const Icon(Icons.close, color: Colors.white70),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => showReciterPicker(context, controller),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    controller.reciter.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.gold, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          _RepeatButton(repeat: controller.repeat, onTap: _cycleRepeat),
          IconButton(
            tooltip: 'الآية السابقة',
            onPressed: controller.previous,
            icon: const Icon(Icons.skip_next, color: Colors.white),
          ),
          SizedBox(
            width: 44,
            height: 44,
            child: controller.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.gold),
                  )
                : IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.gold),
                    tooltip: controller.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    onPressed: controller.toggle,
                    icon: Icon(
                      controller.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppColors.primary,
                    ),
                  ),
          ),
          IconButton(
            tooltip: 'الآية التالية',
            onPressed: controller.next,
            icon: const Icon(Icons.skip_previous, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _RepeatButton extends StatelessWidget {
  const _RepeatButton({required this.repeat, required this.onTap});

  final int repeat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = repeat > 1;
    return Tooltip(
      message: 'تكرار الآية للحفظ',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: active ? AppColors.gold : Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.repeat, size: 16, color: active ? AppColors.gold : Colors.white70),
              const SizedBox(width: 3),
              Text(
                '×${arNum(repeat)}',
                style: TextStyle(color: active ? AppColors.gold : Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showReciterPicker(BuildContext context, RecitationController controller) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, scroll) => Column(
        children: [
          Text('اختر القارئ', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              itemCount: reciters.length,
              itemBuilder: (context, i) {
                final r = reciters[i];
                final selected = r.id == controller.reciter.id;
                return ListTile(
                  leading: Icon(
                    selected ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: selected ? AppColors.gold : null,
                  ),
                  title: Text(r.name, style: TextStyle(fontWeight: selected ? FontWeight.w700 : null)),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    controller.setReciter(r);
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
