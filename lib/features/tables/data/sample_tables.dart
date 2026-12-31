import '../models/table_info.dart';

/// Sample table records used until connected to a real backend.
const List<TableInfo> kSampleTables = [
  TableInfo(id: 't1', name: 'T01', seats: 2, status: kTableStatusActive),
  TableInfo(id: 't2', name: 'T02', seats: 4, status: kTableStatusActive),
  TableInfo(id: 't3', name: 'T03', seats: 4, status: kTableStatusActive),
  TableInfo(id: 't4', name: 'T04', seats: 6, status: kTableStatusActive),
  TableInfo(id: 't5', name: 'T05', seats: 2, status: kTableStatusInactive),
  TableInfo(id: 't6', name: 'T06', seats: 8, status: kTableStatusActive),
  TableInfo(id: 't7', name: 'T07', seats: 4, status: kTableStatusActive),
  TableInfo(id: 't8', name: 'T08', seats: 6, status: kTableStatusInactive),
];