import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../app/controllers/home_controller.dart';
import '../../app/models/photo.dart';
import '../widgets/animated_circular_notch.dart';
import '../widgets/photo_list_item.dart';
import 'collections_page.dart';


class HomePage extends NyStatefulWidget<HomeController> {
  static RouteView path = ("/home", (_) => HomePage());

  HomePage({super.key}) : super(child: () => _HomePageState());
}

class _HomePageState extends NyPage<HomePage> with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _homeScrollController = ScrollController();

  late AnimationController _bottomNavBarAnimationController;
  late Animation<double> _fabAndNotchAnimation;

  final double _bottomNavBarHeight = 70.0;
  final double _fabDiameter = 60.0;
  final double _fabMargin = 2.5;

  @override
  get init => () async {
    if (widget.controller.photos.value.isEmpty) {
      await widget.controller.fetchInitialPhotos();
    }
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _bottomNavBarAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), // Thời gian cho animation ẩn/hiện
      value: 1.0,
    );

    _fabAndNotchAnimation = CurvedAnimation(
      parent: _bottomNavBarAnimationController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    // SỬA ĐỔI LỚN: Dùng listener của ScrollController để xử lý
    _homeScrollController.addListener(_handleScroll);
  }

  // HÀM XỬ LÝ SCROLL MỚI - DỰA TRÊN HƯỚNG CUỘN
  void _handleScroll() {
    final direction = _homeScrollController.position.userScrollDirection;

    // Khi người dùng cuộn xuống (nội dung đi lên) -> ẩn thanh bar
    if (direction == ScrollDirection.reverse) {
      // Chỉ gọi reverse nếu animation đang ở trạng thái hiện hoặc đang chạy
      if (_bottomNavBarAnimationController.status != AnimationStatus.reverse &&
          _bottomNavBarAnimationController.status != AnimationStatus.dismissed) {
        _bottomNavBarAnimationController.reverse();
      }
    }
    // Khi người dùng cuộn lên (nội dung đi xuống) -> hiện thanh bar
    else if (direction == ScrollDirection.forward) {
      // Chỉ gọi forward nếu animation đang ở trạng thái ẩn hoặc đang chạy ngược
      if (_bottomNavBarAnimationController.status != AnimationStatus.forward &&
          _bottomNavBarAnimationController.status != AnimationStatus.completed) {
        _bottomNavBarAnimationController.forward();
      }
    }

    // Logic load more giữ nguyên
    if (_homeScrollController.position.pixels >=
        _homeScrollController.position.maxScrollExtent * 0.9) {
      widget.controller.fetchMorePhotos();
    }
  }

  @override
  void dispose() {
    // Quan trọng: Phải remove listener trước khi dispose controller
    _homeScrollController.removeListener(_handleScroll);
    _homeScrollController.dispose();
    _tabController.dispose();
    _bottomNavBarAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget view(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final orientation = MediaQuery.of(context).orientation;
    final appBarHeight =
    orientation == Orientation.portrait ? screenHeight * 0.1 : 56.0;

    return Scaffold(
      primary: false,
      resizeToAvoidBottomInset: false,
      extendBody: true,
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(appBarHeight),
        child: SafeArea(child: TabBar(controller: _tabController, onTap: (index) { if (index == 0) { widget.controller.scrollToTop(_homeScrollController); } }, labelColor: Colors.black, indicatorColor: Colors.black, indicatorSize: TabBarIndicatorSize.tab, indicatorWeight: 3, labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: screenWidth * 0.04,), unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: screenWidth * 0.04,), tabs: const [Tab(text: "HOME"), Tab(text: "COLLECTIONS"),],),),
      ),
      body: TabBarView(
        controller: _tabController, physics: const NeverScrollableScrollPhysics(), children: [_buildHomeTab(), CollectionsPage(),],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: AnimatedBuilder(
        animation: _fabAndNotchAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _fabAndNotchAnimation.value,
            child: child,
          );
        },
        child: FloatingActionButton(
          onPressed: () {},
          backgroundColor: Colors.black,
          shape: const CircleBorder(),
          elevation: 6.0,
          child: SizedBox(
            width: _fabDiameter,
            height: _fabDiameter,
            child: const Icon(Icons.add, color: Colors.white, size: 32),
          ),
        ),
      ),

      bottomNavigationBar: AnimatedBuilder(
        animation: _bottomNavBarAnimationController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, (1 - _bottomNavBarAnimationController.value) * _bottomNavBarHeight),
            child: BottomAppBar(
              height: _bottomNavBarHeight,
              color: Colors.white,
              elevation: 8.0,
              shape: AnimatedCircularNotch(
                growthAnimation: _fabAndNotchAnimation,
                notchMargin: _fabMargin,
              ),
              notchMargin: _fabMargin,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  IconButton(icon: const Icon(Icons.menu), color: Colors.grey.shade700, onPressed: () => _onIconTapped(0)),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.search), color: Colors.grey.shade700, onPressed: () => _onIconTapped(1)),
                  IconButton(icon: const Icon(Icons.sort), color: Colors.grey.shade700, onPressed: () => _onIconTapped(2)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onIconTapped(int index) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tapped on icon index $index'), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),), margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),),);
  }

  Widget _buildHomeTab() {
    final listVerticalPadding = MediaQuery.of(context).size.height * 0.02; final listBottomPadding = _bottomNavBarHeight + 20;

    // Bỏ NotificationListener vì đã dùng ScrollController listener
    return ValueListenableBuilder<List<Photo>>(
      valueListenable: widget.controller.photos,
      builder: (context, photoList, child) {
        if (photoList.isEmpty && !widget.controller.isLoadingMorePhotos) {
          return Center(child: LoadingAnimationWidget.fourRotatingDots(color: Colors.grey.shade400, size: 50,),);
        }
        return ListView.builder(
          padding: EdgeInsets.only(bottom: listBottomPadding, top: listVerticalPadding),
          // Quan trọng: Gắn controller vào ListView
          controller: _homeScrollController,
          itemCount: photoList.length + (widget.controller.isLoadingMorePhotos ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= photoList.length) {
              return const Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator(color: Colors.black)),);
            }
            final photo = photoList[index];
            return PhotoListItem(photo: photo);
          },
        );
      },
    );
  }
}