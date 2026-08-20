import 'package:flutter/material.dart';
import '../models/medicine_record.dart';
import '../database/database_helper.dart';

class MedicineProvider extends ChangeNotifier {
  List<MedicineRecord> _records = [];

  List<MedicineRecord> get records => _records;

  // Load all records from the database into memory, then notify
  // any screen listening to this provider to rebuild.
  Future<void> loadRecords() async {
    _records = await DatabaseHelper.instance.getAllRecords();
    notifyListeners();
  }

  // Add a new record to the database, then refresh the in-memory list.
  Future<void> addRecord(MedicineRecord record) async {
    await DatabaseHelper.instance.insertRecord(record);
    await loadRecords();
  }

  // Delete a record by id, then refresh the in-memory list.
  Future<void> deleteRecord(int id) async {
    await DatabaseHelper.instance.deleteRecord(id);
    await loadRecords();
  }

  // Search records by name and update the in-memory list with results.
  Future<void> searchRecords(String query) async {
    if (query.isEmpty) {
      await loadRecords();
    } else {
      _records = await DatabaseHelper.instance.searchRecords(query);
      notifyListeners();
    }
  }
}