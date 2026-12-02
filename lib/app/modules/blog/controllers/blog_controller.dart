import 'package:get/get.dart';

import '../../../core/utils/paged_controller.dart';
import '../../../data/models/blog.dart';
import '../../../data/repositories/blog_repository.dart';
import '../../../routes/app_links.dart';

class BlogController extends PagedController<BlogPost> {
  BlogController(this._repository);

  final BlogRepository _repository;

  @override
  Future<Paged<BlogPost>> fetch(int page) => _repository.posts(page: page);

  @override
  Object keyOf(BlogPost item) => item.slug;

  /// The post goes along, so its title and cover show before the text loads.
  void open(BlogPost post) => Get.toNamed<void>(AppLinks.blogDetail(post.slug), arguments: post);
}
