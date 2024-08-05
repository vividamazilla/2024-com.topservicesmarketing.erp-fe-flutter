import 'package:tsm/tools.dart';
import 'package:tsm/view_models/app_vm.dart';

class ProviderCtrl {
  static List<SingleChildWidget> providers = [
    ...independentServices,
    ...dependentServices,
  ];
  static List<SingleChildWidget> independentServices = [
    ChangeNotifierProvider(create: (_) => AppViewModel()),
  ];
  static List<SingleChildWidget> dependentServices = [];
}

//This is ProxyProvider custom other provider service
