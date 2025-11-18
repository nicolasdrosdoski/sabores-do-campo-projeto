import 'package:flutter/material.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:sabores_do_campo/app_routes.dart';
import 'package:sabores_do_campo/models/banner_model.dart';
import 'package:sabores_do_campo/models/product_model.dart';
import 'package:sabores_do_campo/pages/page_states.dart';
import 'package:sabores_do_campo/services/firestore_services.dart';
import 'package:sabores_do_campo/widgets/banners_widgets.dart';

enum PageState { loading, success, error, noConnection }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  PageState _pageStatus = PageState.loading;

  final FirestoreServices _firestoreServices = FirestoreServices();

  List<ProductModel> _offersList = [];
  List<BannerModel> _bannerList = [];
  List<ProductModel> _newProductsList = [];

  @override
  void initState() {
    super.initState();
    retrieveData();
  }

  Future<void> retrieveData() async {
    if (_pageStatus != PageState.loading) {
      setState(() {
        _pageStatus = PageState.loading;
      });
    }

    try {
      final result = await Future.wait([
        _firestoreServices.getOffers(),
        _firestoreServices.getNewProducts(),
      ]);
      _bannerList = await _firestoreServices.getBanners();

      if (mounted) {
        setState(() {
          _offersList = result[0];
          _newProductsList = result[1];
          _bannerList;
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

  Widget _buildOffers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Text(
            'Ofertas do dia',
            style: TextStyle(fontWeight: FontWeight.w400, fontSize: 20),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 15, right: 15),
          child: SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _offersList.length,
              itemBuilder: (context, index) {
                final currentlyProduct = _offersList[index];

                return ProductBannerWidget(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.productDetail,
                      arguments: _offersList[index],
                    );
                  },
                  product: currentlyProduct,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewProducts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Text(
            'Novos Produtos',
            style: TextStyle(fontWeight: FontWeight.w400, fontSize: 20),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 15, right: 15),
          child: SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _newProductsList.length,
              itemBuilder: (context, index) {
                final currentlyProduct = _newProductsList[index];

                return ProductBannerWidget(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.productDetail,
                      arguments: _newProductsList[index],
                    );
                  },
                  product: currentlyProduct,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Widget _bestSellers() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
  //         child: Text(
  //           'Mais Vendidos',
  //           style: TextStyle(fontWeight: FontWeight.w400, fontSize: 20),
  //         ),
  //       ),
  //       Padding(
  //         padding: const EdgeInsets.only(left: 15, right: 15),
  //         child: SizedBox(
  //           height: 120,
  //           child: ListView(scrollDirection: Axis.horizontal, children: [

  //             ],
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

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
        return _buildBody();
    }
  }

  Widget _buildBody() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          centerTitle: true,
          toolbarHeight: 200,
          title: Image.asset('assets/images/logowhite.png', height: 200),
        ),

        const SizedBox(height: 15),

        if (_bannerList.isNotEmpty)
          FlutterCarousel.builder(
            itemCount: _bannerList.length,
            itemBuilder: (context, int itemIndex, int pageViewIndex) {
              return PromotionBanner(
                productUid: _bannerList[itemIndex].productUid,
                imgUrl: _bannerList[itemIndex].imgUrl,
                onTap: () {},
              );
            },
            options: FlutterCarouselOptions(
              autoPlay: true,
              aspectRatio: 1.5,
              viewportFraction: 1,
              initialPage: 0,
              indicatorMargin: 20,
              enableInfiniteScroll: true,
              slideIndicator: CircularWaveSlideIndicator(),
            ),
          ),
        _buildOffers(),
        const SizedBox(height: 5),
        _buildNewProducts(),
        const SizedBox(height: 15),
        // _bestSellers(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _pageStateWidget();
  }
}
