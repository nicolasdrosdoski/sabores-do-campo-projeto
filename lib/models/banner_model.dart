class BannerModel {
  final String productUid;
  final String imgUrl;
  final bool status;

  BannerModel({
    required this.productUid,
    required this.imgUrl,
    required this.status,
  });

  factory BannerModel.fromMap(Map<String, dynamic> data) {
    return BannerModel(
      productUid: data['productUid'],
      imgUrl: data['imgUrl'],
      status: data['status'],
    );
  }
}
