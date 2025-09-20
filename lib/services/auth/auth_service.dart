import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:twitter_clone/services/database/database_service.dart';

class AuthService {

final FirebaseAuth _auth = FirebaseAuth.instance;

User?  currentUser() => _auth.currentUser;
String  currentUid() => _auth.currentUser!.uid;


Future<UserCredential> registerUser (String email, String password) async {
 try{
  UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
  return userCredential;
 } on FirebaseException catch(e){
  throw Exception(e.code);
 } 

}

Future<UserCredential> loginUser (String email, String password) async {
  try{
    UserCredential userCredential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return userCredential;
  } on FirebaseException catch(e){
    throw Exception(e.code);
  }
}

Future<void> logOutUser () async {
    await _auth.signOut();
}

Future<void> deleteAccount () async {
  User? user = currentUser();
  if(user!=null){
    await DatabaseService().deleteUserInfoInFirebase(user.uid);
    //delete user auth details
    await user.delete();
  }
}

}