import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// 最近のログインから時間が経っていて、削除の前に再ログインが必要なときの例外。
/// [providerId] は 'password' / 'google.com' / 匿名ログインならそれ以外の値。
class ReauthenticationRequiredException implements Exception {
  const ReauthenticationRequiredException(this.providerId);
  final String providerId;
}

/// 自分のデータ（Firestore）とアカウント（Firebase Authentication）を、
/// まとめて削除する。
class AccountDeletionService {
  AccountDeletionService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) return;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  Future<void> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final account = await GoogleSignIn.instance.authenticate();
    await user.reauthenticateWithCredential(
      GoogleAuthProvider.credential(idToken: account.authentication.idToken),
    );
  }

  /// 投稿・コメント・育児記録・AI対話履歴・地図の灯りなど、
  /// このアカウントに紐づくFirestore上のデータを削除したうえで、
  /// Firebase Authenticationのアカウント自体を削除する。
  ///
  /// 最近のログインが古いと、Firebaseの仕様で削除がブロックされ
  /// [ReauthenticationRequiredException] を投げる。呼び出し側は再ログイン後、
  /// もう一度このメソッドを呼び直すこと。
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    final uid = user?.uid;
    if (user == null || uid == null) return;

    await _deleteOwnPosts(uid);
    await _deleteOwnCommentsOnOtherPosts(uid);
    await _deleteCollection(
      _db.collection('users').doc(uid).collection('records'),
    );
    await _deleteCollection(
      _db.collection('users').doc(uid).collection('ai_chats'),
    );
    await _db.collection('users').doc(uid).delete();
    await _deleteCollection(
      _db.collection('presence').doc(uid).collection('cheers'),
    );
    await _db.collection('presence').doc(uid).delete();

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login') rethrow;
      final providerId = user.providerData.isNotEmpty
          ? user.providerData.first.providerId
          : 'anonymous';
      throw ReauthenticationRequiredException(providerId);
    }
  }

  Future<void> _deleteCollection(
    CollectionReference<Map<String, dynamic>> col,
  ) async {
    final docs = await col.limit(400).get();
    if (docs.docs.isEmpty) return;
    final batch = _db.batch();
    for (final d in docs.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  /// 自分が作った投稿を、コメントごと削除する
  Future<void> _deleteOwnPosts(String uid) async {
    final posts = await _db
        .collection('posts')
        .where('authorId', isEqualTo: uid)
        .get();
    for (final post in posts.docs) {
      await _deleteCollection(post.reference.collection('comments'));
      await post.reference.delete();
    }
  }

  /// 他の人の投稿に残した自分のコメントを削除する。
  /// collectionGroup クエリ用の複合インデックスがまだ無いと失敗することがあるが、
  /// アカウント削除自体は止めず、そのまま進める。
  Future<void> _deleteOwnCommentsOnOtherPosts(String uid) async {
    try {
      final comments = await _db
          .collectionGroup('comments')
          .where('authorId', isEqualTo: uid)
          .get();
      for (final comment in comments.docs) {
        final postRef = comment.reference.parent.parent;
        await comment.reference.delete();
        if (postRef != null) {
          await postRef.update({'commentCount': FieldValue.increment(-1)});
        }
      }
    } catch (_) {
      // インデックス未作成などで取得できない場合は、他の削除処理を優先して続行する
    }
  }
}
