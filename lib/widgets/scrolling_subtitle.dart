import 'dart:async';

import 'package:flutter/material.dart';

class ScrollingSubtitle extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const ScrollingSubtitle(this.text, {super.key, this.style});

  @override
  State<ScrollingSubtitle> createState() => _ScrollingSubtitleState();
}

class _ScrollingSubtitleState extends State<ScrollingSubtitle> {
  final ScrollController _controller = ScrollController();
  Timer? _startTimer;
  Timer? _returnTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleScroll());
  }

  void _scheduleScroll() {
    _cancelTimers();
    if (!mounted || !_controller.hasClients) return;
    final maxExtent = _controller.position.maxScrollExtent;
    if (maxExtent <= 2) return;

    final durationMs = (maxExtent * 35).round().clamp(900, 3500);
    _startTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted || !_controller.hasClients) return;
      _controller
          .animateTo(
            maxExtent,
            duration: Duration(milliseconds: durationMs),
            curve: Curves.easeInOut,
          )
          .then((_) {
            if (!mounted || !_controller.hasClients) return;
            _returnTimer = Timer(const Duration(milliseconds: 1000), () {
              if (!mounted || !_controller.hasClients) return;
              _controller.animateTo(
                0,
                duration: Duration(milliseconds: durationMs),
                curve: Curves.easeInOut,
              );
            });
          });
    });
  }

  void _cancelTimers() {
    _startTimer?.cancel();
    _startTimer = null;
    _returnTimer?.cancel();
    _returnTimer = null;
  }

  @override
  void didUpdateWidget(covariant ScrollingSubtitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_controller.hasClients) {
          _controller.jumpTo(0);
        }
        _scheduleScroll();
      });
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Text(
        widget.text,
        maxLines: 1,
        softWrap: false,
        style: widget.style,
      ),
    );
  }
}
