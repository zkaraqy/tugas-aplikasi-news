import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled9/controllers/home_controller.dart';
import '../models/article_model.dart';

/// Controller untuk Detail Page (Menggunakan konsep MVC)
class DetailController extends GetxController {
  // Article yang akan ditampilkan di detail page
  late ArticleModel? article;
  final currentLang = ''.obs;
  final HomeController homeController = Get.find<HomeController>();
  
  @override
  void onInit() {
    super.onInit();
    article = Get.arguments as ArticleModel?;
    currentLang.value = homeController.currentLang.value;
  }
  
  /// Method untuk share article (bisa dikembangkan dengan package share)
  void shareArticle() {
    // TODO: Implement share functionality
    Share.share("Check out this article: ${article?.url ?? '-'}");
    // Get.snackbar(
    //   'Info',
    //   'Fitur share akan segera hadir',
    //   snackPosition: SnackPosition.BOTTOM,
    // );
  }
  
  /// Method untuk bookmark article (bisa dikembangkan dengan local storage)
  void bookmarkArticle() {
    // TODO: Implement bookmark functionality
    Get.snackbar(
      'Info',
      'Artikel berhasil di-bookmark',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
