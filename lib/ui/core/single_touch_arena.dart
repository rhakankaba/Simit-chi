import 'package:flutter/material.dart';

/// Tek parmak atış odaklı oyun dokunma alanı.
/// Birinci parmak güç doldururken nişan açısının sıçramasını ve atışın iptal
/// olmasını engeller; ikinci parmak verildiyse yalnızca engel etkileşimlerine
/// (kedi/afacan kovma, peştemal kaydırma vb.) yönlendirilir.
class SingleTouchArena extends StatefulWidget {
  const SingleTouchArena({
    super.key,
    required this.onDown,
    required this.onMove,
    required this.onUp,
    required this.onCancel,
    this.onSecondaryDown,
    this.onSecondaryMove,
    this.onSecondaryUp,
    this.onSecondaryCancel,
    required this.child,
  });

  final ValueChanged<Offset> onDown;
  final ValueChanged<Offset> onMove;
  final VoidCallback onUp;
  final VoidCallback onCancel;
  final ValueChanged<Offset>? onSecondaryDown;
  final ValueChanged<Offset>? onSecondaryMove;
  final VoidCallback? onSecondaryUp;
  final VoidCallback? onSecondaryCancel;
  final Widget child;

  @override
  State<SingleTouchArena> createState() => _SingleTouchArenaState();
}

class _SingleTouchArenaState extends State<SingleTouchArena> {
  int? _activePointerId;
  int? _secondaryPointerId;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        if (_activePointerId == null) {
          _activePointerId = event.pointer;
          widget.onDown(event.localPosition);
          return;
        }
        // Birinci parmak güç doldururken ikinci parmak yalnızca engel
        // dokunuşu/kaydırması için yönlendirilir; atışı iptal etmez veya nişanı bozmaz.
        if (_secondaryPointerId == null && widget.onSecondaryDown != null) {
          _secondaryPointerId = event.pointer;
          widget.onSecondaryDown!(event.localPosition);
        }
      },
      onPointerMove: (event) {
        if (_activePointerId == event.pointer) {
          widget.onMove(event.localPosition);
        } else if (_secondaryPointerId == event.pointer) {
          widget.onSecondaryMove?.call(event.localPosition);
        }
      },
      onPointerUp: (event) {
        if (_activePointerId == event.pointer) {
          _activePointerId = null;
          widget.onUp();
        } else if (_secondaryPointerId == event.pointer) {
          _secondaryPointerId = null;
          widget.onSecondaryUp?.call();
        }
      },
      onPointerCancel: (event) {
        if (_activePointerId == event.pointer) {
          _activePointerId = null;
          widget.onCancel();
        } else if (_secondaryPointerId == event.pointer) {
          _secondaryPointerId = null;
          widget.onSecondaryCancel?.call();
        }
      },
      child: widget.child,
    );
  }
}
