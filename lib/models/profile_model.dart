class ProfileModel {
  final String idprofile;
  final String nomecompleto;
  final String email;

  ProfileModel({
    required this.idprofile,
    required this.nomecompleto,
    required this.email,
  }
  );

  factory ProfileModel.fromMap(Map<String,dynamic> data){
    return ProfileModel(
       idprofile: data ['idprofile]'],
       nomecompleto: data ['nomecompleto'],
       email: data ['email']
       );
   }
}