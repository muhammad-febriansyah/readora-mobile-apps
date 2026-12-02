import '../../../core/utils/paged_controller.dart';
import '../../../data/models/account.dart';
import '../../../data/repositories/account_repository.dart';

class OrdersController extends PagedController<OrderItem> {
  OrdersController(this._repository);

  final AccountRepository _repository;

  @override
  Future<Paged<OrderItem>> fetch(int page) => _repository.orders(page: page);

  @override
  Object keyOf(OrderItem item) => item.id;
}
