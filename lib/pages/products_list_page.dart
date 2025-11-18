import 'package:flutter/material.dart';
import 'package:sabores_do_campo/models/product_model.dart';
import 'package:sabores_do_campo/pages/page_states.dart';
import 'package:sabores_do_campo/pages/product_detail_page.dart';
import 'package:sabores_do_campo/services/firestore_services.dart';
import 'package:sabores_do_campo/widgets/banners_widgets.dart';

enum PageState { loading, success, error, noConnection }

class ProductsListPage extends StatefulWidget {
  const ProductsListPage({super.key});

  @override
  State<ProductsListPage> createState() => _ProductsListPageState();
}

class _ProductsListPageState extends State<ProductsListPage> {
  PageState _pageStatus = PageState.success;

  final FirestoreServices _firestoreServices = FirestoreServices();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  final List<String> _categories = [
    'Todos',
    'Frutas',
    'Verduras',
    'Legumes',
    'Lacticínios',
    'Congelados',
    'Outros',
  ];
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _categories.first;
    retrieveData();
  }

  Future<void> retrieveData() async {
    if (_pageStatus != PageState.loading) {
      setState(() {
        _pageStatus = PageState.loading;
      });
    }

    try {
      final result = await Future.wait([_firestoreServices.getAllProducts()]);

      if (mounted) {
        setState(() {
          _allProducts = result[0];
          _filteredProducts = List.from(_allProducts);
          _pageStatus = PageState.success;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _pageStatus = PageState.error;
        });
        debugPrint('Erro $e');
      }
    }
  }

  void _applyFilter() {
    setState(() {
      if (_selectedCategory == 'Todos') {
        _filteredProducts = List.from(_allProducts);
      } else {
        _filteredProducts = _allProducts
            .where((product) => product.category == _selectedCategory)
            .toList();
      }
    });
  }

  void _handleQuantityChanged(ProductModel product, int quantity) {
    if (quantity == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.productName} removido do carrinho.')),
      );
    }
  }

  Widget _pageStateWidget() {
    switch (_pageStatus) {
      case PageState.loading:
        return const Center(child: CircularProgressIndicator());

      case PageState.error:
        return const Center(child: Text('Erro ao carregar a página'));

      case PageState.noConnection:
        return ErrorState(
          imageAsset: 'imageAsset',
          title: 'Sem conexão com a internet.',
          message: 'Verifique sua conexão!',
        );
      case PageState.success:
        return NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                floating: true,
                snap: true,
                automaticallyImplyLeading: true,
                elevation: 0,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.zero,
                  centerTitle: true,
                  background: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextField(
                            decoration: InputDecoration(
                              hintText: 'Pesquisar produtos...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey[200],
                            ),
                          ),
                          const SizedBox(height: 8),

                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                final category = _categories[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(category),
                                    selected: _selectedCategory == category,
                                    onSelected: (bool selected) {
                                      if (selected) {
                                        setState(() {
                                          _selectedCategory = category;
                                          _applyFilter();
                                        });
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
          body: GridView.builder(
            padding: const EdgeInsets.all(15),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 5,
              mainAxisSpacing: 10,
              childAspectRatio: 0.6,
            ),
            itemCount: _filteredProducts.length,
            itemBuilder: (context, index) {
              final currentlyProduct = _filteredProducts[index];
              return CatalogProductItem(
                product: currentlyProduct,
                onProductTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProductDetailPage(product: currentlyProduct),
                    ),
                  );
                },
                onQuantityChanged: _handleQuantityChanged,
              );
            },
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _pageStateWidget();
  }
}
