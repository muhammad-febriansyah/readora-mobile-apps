import 'package:material_ui/material_ui.dart';

/// A person's name on one line that never ends in dots. Takes the longest form
/// that fits: the full name, the first two words, the first word with an
/// initial, or the first word, which gets smaller when even that is too long.
class AppFittingName extends StatelessWidget {
  const AppFittingName({super.key, required this.name, required this.style});

  final String name;
  final TextStyle style;

  static List<String> _forms(String name) {
    final words = name.trim().split(RegExp(r'\s+'));

    return [
      words.join(' '),
      if (words.length > 2) words.take(2).join(' '),
      if (words.length > 1) '${words.first} ${words[1].characters.first}.',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final forms = _forms(name);
    final shortest = name.trim().split(RegExp(r'\s+')).first;

    return Semantics(
      label: name,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(textDirection: direction, textScaler: scaler, maxLines: 1);

          bool fits(String text) {
            painter
              ..text = TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style))
              ..layout();

            return painter.width <= constraints.maxWidth;
          }

          final form = forms.where(fits).firstOrNull;
          painter.dispose();

          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(form ?? shortest, maxLines: 1, softWrap: false, style: style),
          );
        },
      ),
    );
  }
}
