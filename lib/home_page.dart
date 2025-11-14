import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_product_page.dart';
import 'detail_page.dart';
// import 'profile_page.dart'; // TODO: ProfilePage 구현 후 주석 해제

/// 메인 화면 (Item Page)
class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: const Text("SHRINE"),
        leading: IconButton(
          icon: const Icon(Icons.person_outline),
          onPressed: () {
            // TODO: 프로필 페이지로 이동하는 로직 구현
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(builder: (_) => const ProfilePage()),
            // );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddProductPage()),
              );
            },
          ),
        ],
      ),
      body: const ProductListView(),
      resizeToAvoidBottomInset: false,
    );
  }
}

/// Firestore에서 product 컬렉션을 읽어서 카드 리스트로 보여주는 위젯
class ProductListView extends StatelessWidget {
  const ProductListView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('product')
          .orderBy('createdAt', descending: true) // createdAt 필드 기준 최신순 정렬
          .snapshots(),
      builder: (context, snapshot) {
        // 로딩 중
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        // 에러
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        // 데이터 없음
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const _EmptyProductView();
        }

        // 문서 리스트
        final products = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final doc = products[index];
            final data = doc.data() as Map<String, dynamic>;
            print('imageUrl of ${doc.id}: ${data['imageUrl']}'); 

            return ProductCard(
              productId: doc.id,
              name: data['name'] ?? 'No Name',
              price: data['price'] ?? 0,
              imageUrl: data['imageUrl'] ?? '',
            );
          },
        );
      },
    );
  }
}

/// 상품이 하나도 없을 때 보여주는 위젯
class _EmptyProductView extends StatelessWidget {
  const _EmptyProductView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            '아직 등록된 상품이 없어요.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            '첫 번째 상품을 등록해보세요!',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('상품 추가하기'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddProductPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card 하나 (이미지 + 이름 + 가격 + more 버튼)
class ProductCard extends StatelessWidget {
  final String productId;
  final String name;
  final dynamic price; // int, double, String 모두 받을 수 있게 dynamic
  final String imageUrl;

  const ProductCard({
    Key? key,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 상품 이미지 영역
          AspectRatio(
            aspectRatio: 16 / 9,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.image_not_supported, size: 40),
                      );
                    },
                  )
                : const Center(
                    child: Icon(Icons.image, size: 40),
                  ),
          ),

          // 이름 + 가격 + more 버튼
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 이름 + 가격
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('\$ $price'),
                    ],
                  ),
                ),

                // more 버튼 → DetailPage로 이동
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(productId: productId),
                      ),
                    );
                  },
                  child: const Text(
                    'more',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
