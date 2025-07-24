import 'package:flutter/material.dart';

final class Tabs extends StatefulWidget {
  final int tabsNumbers;
  final List<Widget> listTabs;
  final List<Widget> listBody;
  final Widget? floatingActionButton;
  final Color labelColor;
  final Color indicatorColor;

  const Tabs({
    super.key,
    required this.tabsNumbers,
    required this.listTabs,
    required this.listBody,
    this.floatingActionButton,
    required this.labelColor,
    required this.indicatorColor,
  });

  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: widget.tabsNumbers,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: TabBar(
            tabs: widget.listTabs,
            labelColor: widget.labelColor,
            indicatorColor: widget.indicatorColor,
          ),
          body: TabBarView(children: widget.listBody),
          floatingActionButton: widget.floatingActionButton,
        ),
      ),
    );
  }
}
