import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class MarqueeList extends StatefulWidget {
  final List<Widget> children;
  final double scrollSpeed;
  final double spacing;

  const MarqueeList({
    super.key,
    required this.children,
    this.scrollSpeed = 40.0,
    this.spacing = 8.0,
  });

  @override
  State<MarqueeList> createState() => _MarqueeListState();
}

class _MarqueeListState extends State<MarqueeList> with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late Ticker _ticker;
  double _scrollPosition = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _ticker = createTicker(_tick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (mounted) _ticker.start();
    });
  }

  void _tick(Duration elapsed) {
    if (!_scrollController.hasClients || widget.children.isEmpty) return;
    
    setState(() {
      _scrollPosition += widget.scrollSpeed * 0.016;      
      _scrollController.jumpTo(_scrollPosition);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox();

    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final itemIndex = index % widget.children.length;
        return Padding(
          padding: EdgeInsets.only(right: widget.spacing),
          child: widget.children[itemIndex],
        );
      },
    );
  }
}
