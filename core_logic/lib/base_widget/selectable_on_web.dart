import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';


/// Makes the text inside [child] highlightable/copyable on web; a no-op on
/// mobile. Wrap only value/number regions — never headers with chips, clickable
/// rows/cards, or buttons, since selectable text shows a caret cursor over its
/// glyphs and would mask a clickable element's pointer cursor. To carve an
/// interactive island out of a wrapped subtree, use `SelectionContainer.disabled`.
class SelectableOnWeb extends StatelessWidget {
  final Widget child;

  const SelectableOnWeb({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    return SelectionArea(child: child);
  }
}