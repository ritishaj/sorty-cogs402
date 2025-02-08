import 'package:image_picker/image_picker.dart';
class AppUser {
  AppUser({required this.uid, required this.email, this.name, this.pfp, this.sids});
  
  final String uid;
  final String email;
  final String? name;
  final XFile? pfp;
  final List<String>? sids;
}