import 'package:get/get.dart';

/// Empty on purpose: several book lists can be open at once, so each page
/// creates its own controller.
class BookListBinding extends Bindings {
  @override
  void dependencies() {}
}
