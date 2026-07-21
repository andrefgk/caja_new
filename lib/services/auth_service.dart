import 'package:firebase_auth/firebase_auth.dart';
import '../models/usuario_model.dart';
import '../persistence/firestore_repository.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreRepository _db = FirestoreRepository();

  // Escucha los cambios de sesión (si entra o sale un usuario)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 1. Registro de nuevo usuario
  Future<UserCredential?> registrarConEmail(
    String email,
    String password,
    String nombre,
  ) async {
    try {
      // Crea el usuario en Firebase Auth
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Si se creó con éxito, guarda sus datos extra (como el nombre) en Firestore
      if (cred.user != null) {
        UsuarioModel nuevoUsuario = UsuarioModel(
          uid: cred.user!.uid,
          email: email,
          nombre: nombre,
          createdAt: DateTime.now(),
        );
        await _db.registrarUsuario(nuevoUsuario);
      }
      return cred;
    } catch (e) {
      rethrow; // Lanza el error para mostrarlo en la UI
    }
  }

  // 4. Inicio de sesión con Google
  Future<UserCredential?> iniciarSesionConGoogle() async {
    try {
      // 1. Activar el flujo de inicio de sesión de Google
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      // Si el usuario cierra el modal de Google antes de elegir cuenta, cancelamos
      if (googleUser == null) return null;

      // 2. Obtener los detalles de autenticación de la solicitud
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // 3. Crear una credencial para Firebase
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Iniciar sesión en Firebase con esa credencial
      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      // 5. ¡IMPORTANTE! Si es la primera vez que este usuario entra, lo guardamos en nuestra base de datos
      if (userCredential.user != null) {
        if (userCredential.additionalUserInfo?.isNewUser ?? true) {
          UsuarioModel nuevoUsuario = UsuarioModel(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            nombre: userCredential.user!.displayName ?? 'Usuario de Google',
            createdAt: DateTime.now(),
          );
          await _db.registrarUsuario(nuevoUsuario);
        }
      }

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // 2. Inicio de sesión
  Future<UserCredential?> iniciarSesion(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // 3. Cerrar sesión
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }
}
