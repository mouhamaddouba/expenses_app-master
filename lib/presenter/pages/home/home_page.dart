import 'package:expenses_app/presenter/constants.dart';
import 'package:expenses_app/presenter/pages/balance/balance_page.dart';
import 'package:expenses_app/presenter/pages/home/widget/bottom_navigation_widget.dart';
import 'package:expenses_app/presenter/pages/home/widget/open_camera_button_widget.dart';
import 'package:expenses_app/presenter/pages/home/widget/tab_item_widget.dart';
import 'package:expenses_app/presenter/pages/report/report_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int tabNumber = 0;
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(
      initialIndex: 0,
      length: 2,
      vsync: this,
    );
    _tabController.addListener(() {
      setState(() {
        tabNumber = _tabController.index;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xffEEEEEE),
        bottomNavigationBar: BottomNavigationWidget(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: OpenCameraButtonWidget(),
        appBar: AppBar(
            backgroundColor: Colors.white,
            bottom: TabBar(
              controller: _tabController,
              onTap: (tabNum) {
                setState(() {
                  tabNumber = tabNum;
                  print("*****$tabNum");
                });
              },
              labelColor: Constants.purple,
              unselectedLabelColor: Constants.unselectedLabelColor,
              indicatorColor: Constants.purple,
              indicatorWeight: 3,
              tabs: [
                Tab(
                  child: TabItemWidget(
                    icon: 'assets/this_month_icon.svg',
                    text: 'This Month',
                    iconColor: tabNumber == 0
                        ? Constants.purple
                        : Constants.unselectedLabelColor,
                  ),
                ),
                Tab(
                  child: TabItemWidget(
                    icon: 'assets/receipt_icon.svg',
                    text: 'Receipt list',
                    iconColor: tabNumber == 1
                        ? Constants.purple
                        : Constants.unselectedLabelColor,
                  ),
                ),
              ],
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 20, top: 10, bottom: 8),
              child: SvgPicture.asset(
                'assets/baitoko_logo.svg',
                width: 25.0,
                height: 70.0,
              ),
            )),
        body: Column(
          children: [
            Expanded(
                child: TabBarView(
              controller: _tabController,
              children: [
                BalancePage(),
                ReportPage(),
              ],
            )),
            // BottomNavigationWidget()
          ],
        ),
      ),
    );
  }
}
