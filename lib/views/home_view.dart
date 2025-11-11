import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../controllers/home_controller.dart';
import '../utils/app_colors.dart';
import '../utils/date_formatter.dart';
import '../routes/app_routes.dart';

/// View untuk Home Page (Menggunakan konsep MVC)
/// Menampilkan list berita dengan kategori
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'News App - MVC',
          style: TextStyle(fontFamily: 'Noticia'),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list_alt),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category tabs
          _buildCategoryTabs(),

          // News list
          Expanded(
            child: Obx(() {
              // Menampilkan loading indicator
              if (controller.isLoading.value) {
                return Skeletonizer(
                  child: ListView.builder(
                    itemCount: 6,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image skeleton
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              child: Container(
                                width: double.infinity,
                                height: 200,
                                color: Colors.grey[300],
                              ),
                            ),
                            // Content skeleton
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    height: 20,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    height: 14,
                                    color: Colors.grey[300],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    width: 100,
                                    height: 12,
                                    color: Colors.grey[300],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }

              // Menampilkan error message
              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.fetchNews,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                );
              }

              // Menampilkan empty state
              if (controller.articles.isEmpty) {
                return const Center(child: Text('Tidak ada berita'));
              }

              // Menampilkan list berita
              return RefreshIndicator(
                onRefresh: controller.refreshNews,
                child: ListView.builder(
                  itemCount: controller.articles.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final article = controller.articles[index];
                    return _buildNewsCard(article);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 80,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),

          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(0, -1),
              blurRadius: 4,
            ),
          ],
        ),
        child: Container(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.home,
                  color: AppColors.primary,
                  size: 24,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(64)),
                  ),
                ),
                onPressed: () {
                  // Already on home, do nothing
                },
              ),

              IconButton(
                icon: const Icon(Icons.bookmark_border, color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Widget untuk category tabs
  Widget _buildCategoryTabs() {
    return Container(
      height: 50,
      color: AppColors.surface,
      child: Obx(
        () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            final isSelected = controller.selectedCategory.value == category;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              child: ChoiceChip(
                label: Text(
                  category.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => controller.changeCategory(category),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
              ),
            );
          },
        ),
      ),
    );
  }

  /// Widget untuk card berita
  Widget _buildNewsCard(article) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Navigate ke detail page dengan mengirim data article
          Get.toNamed(AppRoutes.detail, arguments: article);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (article.urlToImage != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: CachedNetworkImage(
                  imageUrl: article.urlToImage!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.background,
                    child: Skeletonizer(
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        color: Colors.grey[300],
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.background,
                    child: const Icon(Icons.image_not_supported, size: 50),
                  ),
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Description
                  if (article.description != null)
                    Text(
                      article.description!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 12),

                  // Author & Date
                  Row(
                    children: [
                      if (article.author != null) ...[
                        const Icon(
                          Icons.person,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            article.author!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else ...[
                        const Expanded(child: SizedBox()),
                      ],
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Obx(() {
                        return Text(
                          DateFormatter.formatDate(
                            article.publishedAt,
                            controller.currentLang.value,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Dialog untuk search
  void _showSearchDialog(BuildContext context) {
    final searchController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Cari Berita'),
        content: TextField(
          controller: searchController,
          decoration: const InputDecoration(
            hintText: 'Masukkan kata kunci...',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              controller.searchNews(value);
              Get.back();
            }
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                controller.searchNews(searchController.text);
                Get.back();
              }
            },
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }

  /// Dialog untuk filter
  void _showFilterDialog(BuildContext context) {
    final fromDateController = TextEditingController();
    final toDateController = TextEditingController();
    String selectedLanguage = '';
    String selectedSortBy = 'publishedAt';

    final languages = {
      '': 'Semua Bahasa',
      'ar': 'Arab',
      'de': 'Jerman',
      'en': 'Inggris',
      'es': 'Spanyol',
      'fr': 'Prancis',
      'he': 'Ibrani',
      'it': 'Italia',
      'nl': 'Belanda',
      'no': 'Norwegia',
      'pt': 'Portugis',
      'ru': 'Rusia',
      'sv': 'Swedia',
      'ud': 'Urdu',
      'zh': 'Mandarin',
    };

    final sortOptions = {
      'relevancy': 'Relevansi',
      'popularity': 'Popularitas',
      'publishedAt': 'Terbaru',
    };

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Filter Berita'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // From Date
                  const Text(
                    'Dari Tanggal:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: fromDateController,
                    decoration: const InputDecoration(
                      hintText: '2025-11-11',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().subtract(
                          const Duration(days: 7),
                        ),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        fromDateController.text = date.toIso8601String().split(
                          'T',
                        )[0];
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // To Date
                  const Text(
                    'Sampai Tanggal:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: toDateController,
                    decoration: const InputDecoration(
                      hintText: '2025-11-11',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        toDateController.text = date.toIso8601String().split(
                          'T',
                        )[0];
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Language
                  const Text(
                    'Bahasa:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedLanguage,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.language),
                    ),
                    items: languages.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedLanguage = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Sort By
                  const Text(
                    'Urutkan:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedSortBy,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.sort),
                    ),
                    items: sortOptions.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSortBy = value ?? 'publishedAt';
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () {
                  // Reset filter
                  controller.fetchNews();
                  Get.back();
                },
                child: const Text('Reset'),
              ),
              ElevatedButton(
                onPressed: () {
                  controller.filterNews(
                    from: fromDateController.text.isNotEmpty
                        ? fromDateController.text
                        : null,
                    to: toDateController.text.isNotEmpty
                        ? toDateController.text
                        : null,
                    language: selectedLanguage.isNotEmpty
                        ? selectedLanguage
                        : null,
                    sortBy: selectedSortBy,
                  );
                  Get.back();
                },
                child: const Text('Terapkan'),
              ),
            ],
          );
        },
      ),
    );
  }
}
