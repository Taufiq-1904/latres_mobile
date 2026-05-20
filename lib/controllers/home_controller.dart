import 'package:get/get.dart';
import '../services/location_service.dart';

class HomeController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final locationService = LocationService.instance;

  void changeTab(int index) {
    selectedIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();
    locationService.requestLocationPermission();
  }
}
