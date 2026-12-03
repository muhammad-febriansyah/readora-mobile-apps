import 'package:get/get.dart';

import '../../../core/utils/app_toast.dart';
import '../../../core/utils/paged_controller.dart';
import '../../../data/models/account.dart';
import '../../../data/providers/api_exception.dart';
import '../../../data/repositories/account_repository.dart';

class BlockedUsersController extends PagedController<BlockedUser> {
  BlockedUsersController(this._repository);

  final AccountRepository _repository;

  @override
  Future<Paged<BlockedUser>> fetch(int page) => _repository.blocks(page: page);

  @override
  Object keyOf(BlockedUser item) => item.id;

  Future<void> unblock(BlockedUser user) async {
    try {
      await _repository.unblock(user.id);
      remove(user);
      AppToast.success('@name tidak lagi diblokir'.trParams({'name': user.name}));
    } on ApiException catch (exception) {
      AppToast.error('Perubahan belum tersimpan'.tr, message: exception.message);
    }
  }
}
