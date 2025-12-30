class BulkImport {
  final String id;
  final String userId;
  final String? accountId;
  final String fileName;
  final String fileFormat;
  final int totalRows;
  final int successfulRows;
  final int failedRows;
  final String status;
  final String? errorLog;
  final String? importDetails;
  final DateTime createdAt;
  final DateTime? completedAt;

  BulkImport({
    required this.id,
    required this.userId,
    this.accountId,
    required this.fileName,
    required this.fileFormat,
    required this.totalRows,
    required this.successfulRows,
    required this.failedRows,
    required this.status,
    this.errorLog,
    this.importDetails,
    required this.createdAt,
    this.completedAt,
  });

  factory BulkImport.fromJson(Map<String, dynamic> json) {
    return BulkImport(
      id: json['id'],
      userId: json['userId'],
      accountId: json['accountId'],
      fileName: json['fileName'],
      fileFormat: json['fileFormat'],
      totalRows: json['totalRows'],
      successfulRows: json['successfulRows'],
      failedRows: json['failedRows'],
      status: json['status'],
      errorLog: json['errorLog'],
      importDetails: json['importDetails'],
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'accountId': accountId,
      'fileName': fileName,
      'fileFormat': fileFormat,
      'totalRows': totalRows,
      'successfulRows': successfulRows,
      'failedRows': failedRows,
      'status': status,
      'errorLog': errorLog,
      'importDetails': importDetails,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }
}