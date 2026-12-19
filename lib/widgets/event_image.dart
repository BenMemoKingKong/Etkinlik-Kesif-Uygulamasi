import 'package:material_ui/material_ui.dart';

/// Etkinlik görseli. Yüklenirken ve yüklenemezse düzgün bir yer tutucu gösterir.
class EventImage extends StatelessWidget {
  final String url;
  const EventImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.event,
        size: 40,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (context, error, stack) => placeholder,
    );
  }
}
