import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB-Y70T_Qn6jPkY4JJmhxFmVqQis6EHR84',
    appId: '1:601743072361:android:44a8a1aedf94d25c5256f8',
    messagingSenderId: '601743072361',
    projectId: 'ecobin-40ddf',
    authDomain: 'ecobin-40ddf.firebaseapp.com',
    storageBucket: 'ecobin-40ddf.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB-Y70T_Qn6jPkY4JJmhxFmVqQis6EHR84',
    appId: '1:601743072361:android:44a8a1aedf94d25c5256f8',
    messagingSenderId: '601743072361',
    projectId: 'ecobin-40ddf',
    storageBucket: 'ecobin-40ddf.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB-Y70T_Qn6jPkY4JJmhxFmVqQis6EHR84',
    appId: '1:601743072361:android:44a8a1aedf94d25c5256f8',
    messagingSenderId: '601743072361',
    projectId: 'ecobin-40ddf',
    storageBucket: 'ecobin-40ddf.appspot.com',
    iosClientId: '601743072361-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com',
    iosBundleId: 'com.ecogreen.ecobin',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB-Y70T_Qn6jPkY4JJmhxFmVqQis6EHR84',
    appId: '1:601743072361:android:44a8a1aedf94d25c5256f8',
    messagingSenderId: '601743072361',
    projectId: 'ecobin-40ddf',
    storageBucket: 'ecobin-40ddf.appspot.com',
    iosClientId: '601743072361-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com',
    iosBundleId: 'com.ecogreen.ecobin',
  );
} 