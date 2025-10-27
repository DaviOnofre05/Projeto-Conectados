import 'package:flutter/material.dart';

final class Tabs extends StatefulWidget {
  final int tabsNumbers;
  final List<Widget> listTabs;
  final List<Widget> listBody;
  final Widget? floatingActionButton;
  final Color labelColor;
  final Color indicatorColor;
  final Function(int)? onTabChanged;
  final bool isScrollable;

  const Tabs({
    super.key,
    required this.tabsNumbers,
    required this.listTabs,
    required this.listBody,
    this.floatingActionButton,
    required this.labelColor,
    required this.indicatorColor,
    this.onTabChanged,
    this.isScrollable = false,
  });

  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.tabsNumbers, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        if (widget.onTabChanged != null) {
          widget.onTabChanged!(_tabController.index);
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: TabBar(
          controller: _tabController,
          tabs: widget.listTabs,
          labelColor: widget.labelColor,
          indicatorColor: widget.indicatorColor,
          isScrollable: widget.isScrollable,
        ),
        body: TabBarView(controller: _tabController, children: widget.listBody),
        floatingActionButton: widget.floatingActionButton,
      ),
    );
  }
}
