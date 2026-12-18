import 'package:flutter/material.dart';
import 'dart:io';

/// Image Gallery - تمام عکس‌های تولید شده را نمایش می‌دهد
/// Shows all 436+ generated images in an interactive gallery
class ImageGallery extends StatefulWidget {
  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  late List<String> imageFiles;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadImageFiles();
  }

  void _loadImageFiles() {
    final imageDir = Directory('/mnt/data');
    imageFiles = imageDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('image_gen_') && f.path.endsWith('.webp'))
        .map((f) => f.path)
        .toList();
    imageFiles.sort();
    print('✅ ${imageFiles.length} عکس بارگذاری شد');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🖼️ گالری عکس‌ها (${imageFiles.length})'),
        centerTitle: true,
      ),
      body: imageFiles.isEmpty
          ? Center(
              child: Text('هیچ عکسی پیدا نشد',
                  style: TextStyle(fontSize: 18, color: Colors.white70)),
            )
          : Column(
              children: [
                // Main image display
                Expanded(
                  flex: 3,
                  child: Container(
                    color: Color(0xFF0f3460),
                    child: PageView.builder(
                      onPageChanged: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      itemCount: imageFiles.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.all(10),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: Color(0xFFFFD700), width: 2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(imageFiles[index]),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Color(0xFF1a1a2e),
                                  child: Icon(Icons.image_not_supported,
                                      size: 80, color: Colors.white30),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Info and thumbnail strip
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Color(0xFF1a1a2e),
                    border: Border(
                      top: BorderSide(color: Color(0xFFFFD700), width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Image info
                      Text(
                        '${_selectedIndex + 1} / ${imageFiles.length}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        imageFiles[_selectedIndex]
                            .split('/')
                            .last
                            .replaceAll('.webp', ''),
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Thumbnail grid
                Expanded(
                  flex: 2,
                  child: GridView.builder(
                    padding: EdgeInsets.all(10),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: imageFiles.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == _selectedIndex;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedIndex = index);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? Color(0xFFFFD700)
                                  : Colors.transparent,
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Image.file(
                              File(imageFiles[index]),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Color(0xFF0f3460),
                                child: Icon(Icons.image,
                                    size: 24, color: Colors.white30),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
