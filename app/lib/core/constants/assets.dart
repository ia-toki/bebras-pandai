import 'package:cloud_firestore/cloud_firestore.dart';

class Assets {
  static const sourceImg = '{sourceImg}';
  static const defaultUrlImg =
      'https://storage.googleapis.com/toki-bebras-proto.appspot.com/uploads';
  static String urlImg = defaultUrlImg;

  static Future<void> loadUrlImgFromFirestore([FirebaseFirestore? db]) async {
    try {
      final firestore = db ?? FirebaseFirestore.instance;
      final doc = await firestore
          .collection('configuration')
          .doc('global_variables')
          .get();
      final remote = doc.data()?['url_img'];
      if (remote is String && remote.isNotEmpty) {
        urlImg = remote.endsWith('/')
            ? remote.substring(0, remote.length - 1)
            : remote;
      }
    } catch (_) {
      // Keep defaultUrlImg fallback if Firestore is unavailable.
    }
  }
  static const flagDir = 'assets/images/flags/';
  static const icon = 'assets/icon/icon.png';
  static const logo = 'assets/images/logo.png';
  static const iconGoogle = 'assets/icon/ic_google.png';
  static const bebrasPandaiText = 'assets/images/bebras-banner.png';
  static const bLogo = 'assets/images/b-logo.svg';
  static const studyBackground = 'assets/images/study-background.jpg';
  static const bebrasMascot = 'assets/images/bebras-mascot.png';
}
