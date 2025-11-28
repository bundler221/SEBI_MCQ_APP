import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/logger.dart';
import '../errors/exceptions.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  
  late final FirebaseFirestore _firestore;
  
  FirestoreService._internal() {
    _firestore = FirebaseFirestore.instance;
    _enableOfflinePersistence();
  }
  
  void _enableOfflinePersistence() {
    try {
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      Logger.info('Firestore offline persistence enabled');
    } catch (e) {
      Logger.error('Failed to enable Firestore persistence', error: e);
    }
  }
  
  Future<Map<String, dynamic>?> getDocument(String path) async {
    try {
      final doc = await _firestore.doc(path).get();
      if (!doc.exists) {
        return null;
      }
      return doc.data();
    } on FirebaseException catch (e) {
      Logger.error('Firestore getDocument failed: $path', error: e);
      throw ServerException('Failed to get document: ${e.message}');
    }
  }
  
  Future<void> setDocument(String path, Map<String, dynamic> data, {bool merge = false}) async {
    try {
      await _firestore.doc(path).set(data, SetOptions(merge: merge));
      Logger.debug('Document set: $path');
    } on FirebaseException catch (e) {
      Logger.error('Firestore setDocument failed: $path', error: e);
      throw ServerException('Failed to set document: ${e.message}');
    }
  }
  
  Future<void> updateDocument(String path, Map<String, dynamic> data) async {
    try {
      await _firestore.doc(path).update(data);
      Logger.debug('Document updated: $path');
    } on FirebaseException catch (e) {
      Logger.error('Firestore updateDocument failed: $path', error: e);
      throw ServerException('Failed to update document: ${e.message}');
    }
  }
  
  Future<String> addSubcollectionDocument(
    String path,
    String subcollection,
    Map<String, dynamic> data,
  ) async {
    try {
      final docRef = await _firestore.doc(path).collection(subcollection).add(data);
      Logger.debug('Subcollection document added: $path/$subcollection/${docRef.id}');
      return docRef.id;
    } on FirebaseException catch (e) {
      Logger.error('Firestore addSubcollectionDocument failed: $path/$subcollection', error: e);
      throw ServerException('Failed to add subcollection document: ${e.message}');
    }
  }
  
  Future<List<Map<String, dynamic>>> getCollection(
    String path, {
    Query Function(Query)? queryBuilder,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection(path);
      
      if (queryBuilder != null) {
        query = queryBuilder(query);
      }
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } on FirebaseException catch (e) {
      Logger.error('Firestore getCollection failed: $path', error: e);
      throw ServerException('Failed to get collection: ${e.message}');
    }
  }
  
  Future<List<Map<String, dynamic>>> getCollectionGroup(
    String collectionName, {
    Query Function(Query)? queryBuilder,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collectionGroup(collectionName);
      
      if (queryBuilder != null) {
        query = queryBuilder(query);
      }
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } on FirebaseException catch (e) {
      Logger.error('Firestore getCollectionGroup failed: $collectionName', error: e);
      throw ServerException('Failed to get collection group: ${e.message}');
    }
  }
  
  Stream<Map<String, dynamic>?> watchDocument(String path) {
    return _firestore.doc(path).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return snapshot.data();
    });
  }
  
  Stream<List<Map<String, dynamic>>> watchCollection(
    String path, {
    Query Function(Query)? queryBuilder,
  }) {
    Query query = _firestore.collection(path);
    
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }
    
    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    });
  }
}
