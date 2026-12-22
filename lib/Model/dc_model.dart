import 'package:makc/Model/project_model.dart';

class DcModel {
  final int id;
  final String? year;
  final String? dcNo;
  final String? dcDate;
  final String dcRef;
  final String? projectRef;
  final String? projectRefRev;
  final int? dcSalesId;
  final String? fieldName;
  final String? fieldMobile;
  final String dcStatus;
  final String? dcRemarks;
  final String? createdBy;
  final String? createdAt;
  final String? updatedAt;
  final String? updatedBy;

  DcModel({
    required this.id,
    this.year,
    this.dcNo,
    this.dcDate,
    required this.dcRef,
    this.projectRef,
    this.projectRefRev,
    this.dcSalesId,
    this.fieldName,
    this.fieldMobile,
    required this.dcStatus,
    this.dcRemarks,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.updatedBy,
  });

  factory DcModel.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']) ?? 0;
    return DcModel(
      id: id,
      year: json['year']?.toString(),
      dcNo: json['dc_no']?.toString(),
      dcDate: json['dc_date']?.toString(),
      dcRef: json['dc_ref']?.toString() ?? 'DC #$id',
      projectRef: json['project_ref']?.toString(),
      projectRefRev: json['project_ref_rev']?.toString(),
      dcSalesId: _parseInt(json['dc_sales_id']),
      fieldName: json['field_name']?.toString(),
      fieldMobile: json['field_mobile']?.toString(),
      dcStatus: json['dc_status']?.toString() ?? 'Pending',
      dcRemarks: json['dc_remarks']?.toString(),
      createdBy: json['created_by']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      updatedBy: json['updated_by']?.toString(),
    );
  }

  String get displayProjectRef {
    if (projectRefRev != null && projectRefRev!.trim().isNotEmpty) {
      return projectRefRev!.trim();
    }
    if (projectRef != null && projectRef!.trim().isNotEmpty) {
      return projectRef!.trim();
    }
    return '-';
  }

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return dcRef.toLowerCase().contains(q) ||
        (dcNo ?? '').toLowerCase().contains(q) ||
        (dcDate ?? '').toLowerCase().contains(q) ||
        (year ?? '').toLowerCase().contains(q) ||
        (projectRef ?? '').toLowerCase().contains(q) ||
        (projectRefRev ?? '').toLowerCase().contains(q) ||
        (fieldName ?? '').toLowerCase().contains(q) ||
        (fieldMobile ?? '').toLowerCase().contains(q) ||
        dcStatus.toLowerCase().contains(q);
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }
}

class DcSubModel {
  final int id;
  final int? dcSubProductId;
  final String productName;
  final String? productModule;
  final String? productImage;
  final String dcSubQnty;
  final String dcSubStatus;

  DcSubModel({
    required this.id,
    this.dcSubProductId,
    required this.productName,
    this.productModule,
    this.productImage,
    required this.dcSubQnty,
    required this.dcSubStatus,
  });

  factory DcSubModel.fromJson(Map<String, dynamic> json) {
    final id = DcModel._parseInt(json['id']) ?? 0;
    return DcSubModel(
      id: id,
      dcSubProductId: DcModel._parseInt(json['dc_sub_product_id']),
      productName: json['product_name']?.toString() ?? 'Item #$id',
      productModule: json['product_module']?.toString(),
      productImage: json['product_image']?.toString(),
      dcSubQnty: json['dc_sub_qnty']?.toString() ?? '0',
      dcSubStatus: json['dc_sub_status']?.toString() ?? 'Pending',
    );
  }
}

class DcPaymentModel {
  final int id;
  final String? quotationRef;
  final String? paymentDate;
  final String? buyerName;
  final String? paymentType;
  final String paymentAmount;
  final String? paymentReference;
  final String? paymentRemarks;

  DcPaymentModel({
    required this.id,
    this.quotationRef,
    this.paymentDate,
    this.buyerName,
    this.paymentType,
    required this.paymentAmount,
    this.paymentReference,
    this.paymentRemarks,
  });

  factory DcPaymentModel.fromJson(Map<String, dynamic> json) {
    final id = DcModel._parseInt(json['id']) ?? 0;
    return DcPaymentModel(
      id: id,
      quotationRef: json['quotation_ref']?.toString(),
      paymentDate: json['payment_date']?.toString(),
      buyerName: json['buyer_name']?.toString(),
      paymentType: json['payment_type']?.toString(),
      paymentAmount: json['payment_amount']?.toString() ?? '0.00',
      paymentReference: json['payment_reference']?.toString(),
      paymentRemarks: json['payment_remarks']?.toString(),
    );
  }
}

class DcDetailModel {
  final DcModel dc;
  final List<DcSubModel> subs;
  final ProjectDetailModel? project;
  final String? receivedPayment;
  final List<DcPaymentModel> payments;
  final String? productImageBaseUrl;
  final String? noImageUrl;

  DcDetailModel({
    required this.dc,
    required this.subs,
    this.project,
    this.receivedPayment,
    required this.payments,
    this.productImageBaseUrl,
    this.noImageUrl,
  });

  factory DcDetailModel.fromResponse(Map<String, dynamic> response) {
    final rawData = response['data'] is Map
        ? Map<String, dynamic>.from(response['data'] as Map)
        : response;

    final rawSubs = rawData['subs'];
    final subsList = rawSubs is List
        ? rawSubs
            .whereType<Map>()
            .map((e) => DcSubModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <DcSubModel>[];

    ProjectDetailModel? projectDetail;
    String? received;
    var paymentsList = <DcPaymentModel>[];
    if (rawData['project'] is Map) {
      final projectMap = Map<String, dynamic>.from(rawData['project'] as Map);
      received = projectMap['received_payment']?.toString();
      projectDetail = ProjectDetailModel.fromResponse({
        'data': projectMap,
        'image_url': response['image_url'],
      });
      final rawPayments = projectMap['payment'];
      if (rawPayments is List) {
        paymentsList = rawPayments
            .whereType<Map>()
            .map((e) => DcPaymentModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }

    String? productBase;
    String? noImg;
    final rawImages = response['image_url'];
    if (rawImages is List) {
      for (final entry in rawImages.whereType<Map>()) {
        final key = entry['image_for']?.toString().toLowerCase() ?? '';
        final url = entry['image_url']?.toString();
        if (key == 'product') {
          productBase = url;
        } else if (key == 'no image') {
          noImg = url;
        }
      }
    }

    return DcDetailModel(
      dc: DcModel.fromJson(rawData),
      subs: subsList,
      project: projectDetail,
      receivedPayment: received,
      payments: paymentsList,
      productImageBaseUrl: productBase,
      noImageUrl: noImg,
    );
  }

  String? resolveProductImageUrl(String? rawImage) {
    final trimmed = rawImage?.trim() ?? '';
    if (trimmed.isEmpty) return noImageUrl;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (productImageBaseUrl != null && productImageBaseUrl!.isNotEmpty) {
      final base = productImageBaseUrl!.endsWith('/')
          ? productImageBaseUrl!
          : '${productImageBaseUrl!}/';
      return '$base$trimmed';
    }
    return noImageUrl;
  }
}
