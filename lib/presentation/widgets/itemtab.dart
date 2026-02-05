import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum ItemTabType { trade, garage }

class Itemtab extends StatefulWidget {
  final Function(ItemTabType)? onTabChanged;
  final ItemTabType initialTab;

  const Itemtab({
    super.key,
    this.onTabChanged,
    this.initialTab = ItemTabType.trade,
  });

  @override
  State<Itemtab> createState() => _ItemtabState();
}

class _ItemtabState extends State<Itemtab> {
  late ItemTabType _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  void _onTabTap(ItemTabType tab) {
    setState(() {
      _currentTab = tab;
    });
    widget.onTabChanged?.call(tab);
  }

  @override
  Widget build(BuildContext context) {
    final tradeTab = GestureDetector(
      onTap: () => _onTabTap(ItemTabType.trade),
      behavior: HitTestBehavior.opaque,
      child: Transform.translate(
        offset: Offset(0, _currentTab == ItemTabType.garage ? 8 : 0),
        child: SvgPicture.asset(
          _currentTab == ItemTabType.trade
              ? 'assets/svgs/trade_selected.svg'
              : 'assets/svgs/trade.svg',
        ),
      )
    );

    final garageTab = Transform.translate(
      offset: Offset(88, 0),
      child: GestureDetector(
        onTap: () => _onTabTap(ItemTabType.garage),
        behavior: HitTestBehavior.opaque,
        child: SvgPicture.asset(
          _currentTab == ItemTabType.garage
              ? 'assets/svgs/garagesale_selected.svg'
              : 'assets/svgs/garagesale.svg',
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: _currentTab == ItemTabType.trade
          ? [garageTab, tradeTab] 
          : [tradeTab, garageTab],
    );
  }
}
