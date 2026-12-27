import '../../core/errors/app_exception.dart';
import '../models/transaction.dart';
import '../providers/api_client.dart';

class TransactionRepository {
  TransactionRepository(this._api);

  final ApiClient _api;

  Future<List<TransactionItem>> list() async {
    final data = await _api.request<List<dynamic>>(
      () => _api.dio.get('/transactions'),
    );
    try {
      return data
          .map((item) => TransactionItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      throw const AppException('Data dari server tidak dapat dibaca.');
    }
  }

  Future<TransactionItem> detail(int id) async {
    final data = await _api.request<Map<String, dynamic>>(
      () => _api.dio.get('/transactions/$id'),
    );
    try {
      return TransactionItem.fromJson(data);
    } on Object {
      throw const AppException('Data dari server tidak dapat dibaca.');
    }
  }

  Future<TransactionItem> create(TransactionItem item) async {
    final data = await _api.request<Map<String, dynamic>>(
      () => _api.dio.post('/transactions', data: item.toJson()),
    );
    try {
      return TransactionItem.fromJson(data);
    } on Object {
      throw const AppException('Data dari server tidak dapat dibaca.');
    }
  }
}
