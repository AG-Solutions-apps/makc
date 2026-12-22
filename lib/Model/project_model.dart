class ProjectModel {
  final int id;
  final String? year;
  final String? quotationDate;
  final String? quotationNo;
  final String quotationRef;
  final String? quotationDateRev;
  final String? quotationValidityDate;
  final String? priceValidityDate;
  final String? quotationRefRev;
  final String? quotationFinishWorkDate;
  final int? quotationPreparedId;
  final String? preparedName;
  final String? preparedEmail;
  final String? preparedMobile;
  final int? quotationSalesId;
  final String? salesName;
  final String? salesEmail;
  final String? salesMobile;
  final String? projectStartDate;
  final String? quotationCredentials;
  final int? quotationBuyerId;
  final String buyerName;
  final int? quotationPropertyId;
  final String? propertyName;
  final String? quotationCategoryId;
  final List<String> categoryNames;
  final String? quotationServiceId;
  final List<String> serviceNames;
  final String quotationAmount;
  final String quotationStatus;

  ProjectModel({
    required this.id,
    this.year,
    this.quotationDate,
    this.quotationNo,
    required this.quotationRef,
    this.quotationDateRev,
    this.quotationValidityDate,
    this.priceValidityDate,
    this.quotationRefRev,
    this.quotationFinishWorkDate,
    this.quotationPreparedId,
    this.preparedName,
    this.preparedEmail,
    this.preparedMobile,
    this.quotationSalesId,
    this.salesName,
    this.salesEmail,
    this.salesMobile,
    this.projectStartDate,
    this.quotationCredentials,
    this.quotationBuyerId,
    required this.buyerName,
    this.quotationPropertyId,
    this.propertyName,
    this.quotationCategoryId,
    required this.categoryNames,
    this.quotationServiceId,
    required this.serviceNames,
    required this.quotationAmount,
    required this.quotationStatus,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']) ?? 0;
    return ProjectModel(
      id: id,
      year: json['year']?.toString(),
      quotationDate: json['quotation_date']?.toString(),
      quotationNo: json['quotation_no']?.toString(),
      quotationRef: json['quotation_ref']?.toString() ?? 'PRO-$id',
      quotationDateRev: json['quotation_date_rev']?.toString(),
      quotationValidityDate: json['quotation_validity_date']?.toString(),
      priceValidityDate: json['price_validity_date']?.toString(),
      quotationRefRev: json['quotation_ref_rev']?.toString(),
      quotationFinishWorkDate: json['quotation_finish_work_date']?.toString(),
      quotationPreparedId: _parseInt(json['quotation_prepared_id']),
      preparedName: json['prepared_name']?.toString(),
      preparedEmail: json['prepared_email']?.toString(),
      preparedMobile: json['prepared_mobile']?.toString(),
      quotationSalesId: _parseInt(json['quotation_sales_id']),
      salesName: json['sales_name']?.toString(),
      salesEmail: json['sales_email']?.toString(),
      salesMobile: json['sales_mobile']?.toString(),
      projectStartDate: json['project_start_date']?.toString(),
      quotationCredentials: json['quotation_credentials']?.toString(),
      quotationBuyerId: _parseInt(json['quotation_buyer_id']),
      buyerName: json['buyer_name']?.toString() ?? 'Client #$id',
      quotationPropertyId: _parseInt(json['quotation_property_id']),
      propertyName: json['property_name']?.toString(),
      quotationCategoryId: json['quotation_category_id']?.toString(),
      categoryNames: _splitCsv(json['quotation_category_name']),
      quotationServiceId: json['quotation_service_id']?.toString(),
      serviceNames: _splitCsv(json['quotation_service_name']),
      quotationAmount: json['quotation_amount']?.toString() ?? '0.00',
      quotationStatus: json['quotation_status']?.toString() ?? 'Ongoing',
    );
  }

  String get displayRef =>
      (quotationRefRev != null && quotationRefRev!.trim().isNotEmpty)
          ? quotationRefRev!.trim()
          : quotationRef;

  bool get isCompleted =>
      quotationStatus.trim().toLowerCase().contains('complete');

  bool get hasCredentials =>
      quotationCredentials != null && quotationCredentials!.trim().isNotEmpty;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return quotationRef.toLowerCase().contains(q) ||
        (quotationRefRev ?? '').toLowerCase().contains(q) ||
        buyerName.toLowerCase().contains(q) ||
        (propertyName ?? '').toLowerCase().contains(q) ||
        (salesName ?? '').toLowerCase().contains(q) ||
        (preparedName ?? '').toLowerCase().contains(q) ||
        (quotationCredentials ?? '').toLowerCase().contains(q) ||
        quotationAmount.toLowerCase().contains(q) ||
        quotationStatus.toLowerCase().contains(q) ||
        serviceNames.any((s) => s.toLowerCase().contains(q)) ||
        categoryNames.any((c) => c.toLowerCase().contains(q));
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }

  static List<String> _splitCsv(dynamic raw) {
    if (raw == null) return const [];
    return raw
        .toString()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
}

class ProjectSubModel {
  final int id;
  final int? quotationSubSort;
  final int? quotationSubServiceId;
  final String? subServiceName;
  final int? quotationSubFloorId;
  final String? floorName;
  final int? quotationSubAreaId;
  final String? areaName;
  final int? quotationSubProductId;
  final String productName;
  final String? productModule;
  final String? productImage;
  final String quotationSubPrice;
  final String quotationSubQuantity;
  final String quotationSubAmount;
  final String? quotationSubNotes;
  final dynamic quotationSubIsInstalled;
  final String? quotationSubStatus;

  ProjectSubModel({
    required this.id,
    this.quotationSubSort,
    this.quotationSubServiceId,
    this.subServiceName,
    this.quotationSubFloorId,
    this.floorName,
    this.quotationSubAreaId,
    this.areaName,
    this.quotationSubProductId,
    required this.productName,
    this.productModule,
    this.productImage,
    required this.quotationSubPrice,
    required this.quotationSubQuantity,
    required this.quotationSubAmount,
    this.quotationSubNotes,
    this.quotationSubIsInstalled,
    this.quotationSubStatus,
  });

  factory ProjectSubModel.fromJson(Map<String, dynamic> json) {
    final id = ProjectModel._parseInt(json['id']) ?? 0;
    return ProjectSubModel(
      id: id,
      quotationSubSort: ProjectModel._parseInt(json['quotation_sub_sort']),
      quotationSubServiceId:
          ProjectModel._parseInt(json['quotation_sub_service_id']),
      subServiceName: json['sub_service_name']?.toString(),
      quotationSubFloorId:
          ProjectModel._parseInt(json['quotation_sub_floor_id']),
      floorName: json['floor_name']?.toString(),
      quotationSubAreaId: ProjectModel._parseInt(json['quotation_sub_area_id']),
      areaName: json['area_name']?.toString(),
      quotationSubProductId:
          ProjectModel._parseInt(json['quotation_sub_product_id']),
      productName: json['product_name']?.toString() ?? 'Item #$id',
      productModule: json['product_module']?.toString(),
      productImage: json['product_image']?.toString(),
      quotationSubPrice: json['quotation_sub_price']?.toString() ?? '0.00',
      quotationSubQuantity: json['quotation_sub_quantity']?.toString() ?? '1',
      quotationSubAmount: json['quotation_sub_amount']?.toString() ?? '0.00',
      quotationSubNotes: json['quotation_sub_notes']?.toString(),
      quotationSubIsInstalled: json['quotation_sub_isInstalled'],
      quotationSubStatus: json['quotation_sub_status']?.toString(),
    );
  }

  bool get isInstalled {
    final raw = quotationSubIsInstalled;
    if (raw == null) return false;
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final lower = raw.toString().trim().toLowerCase();
    return lower == '1' ||
        lower == 'true' ||
        lower == 'yes' ||
        lower == 'installed';
  }
}

class ProjectDetailModel {
  final ProjectModel project;
  final String? quotationDiscountAmount;
  final String? quotationConsultancyDesign;
  final String? quotationInstallationAmount;
  final String? quotationBookingConfirmation;
  final String? quotationHardware;
  final String? quotationInstallation;
  final String? quotationRemarks;
  final String? createdBy;
  final String? createdAt;
  final String? updatedAt;
  final String? updatedBy;
  final List<ProjectSubModel> subs;
  final String? productImageBaseUrl;
  final String? noImageUrl;

  ProjectDetailModel({
    required this.project,
    this.quotationDiscountAmount,
    this.quotationConsultancyDesign,
    this.quotationInstallationAmount,
    this.quotationBookingConfirmation,
    this.quotationHardware,
    this.quotationInstallation,
    this.quotationRemarks,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.updatedBy,
    required this.subs,
    this.productImageBaseUrl,
    this.noImageUrl,
  });

  factory ProjectDetailModel.fromResponse(Map<String, dynamic> response) {
    final rawData = response['data'] is Map
        ? Map<String, dynamic>.from(response['data'] as Map)
        : response;

    final rawSubs = rawData['subs'];
    final subsList = rawSubs is List
        ? rawSubs
            .whereType<Map>()
            .map((e) => ProjectSubModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <ProjectSubModel>[];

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

    return ProjectDetailModel(
      project: ProjectModel.fromJson(rawData),
      quotationDiscountAmount: rawData['quotation_discount_amount']?.toString(),
      quotationConsultancyDesign:
          rawData['quotation_consultancy_design']?.toString(),
      quotationInstallationAmount:
          rawData['quotation_installation_amount']?.toString(),
      quotationBookingConfirmation:
          rawData['quotation_booing_confirmation']?.toString() ??
              rawData['quotation_booking_confirmation']?.toString(),
      quotationHardware: rawData['quotation_hardware']?.toString(),
      quotationInstallation: rawData['quotation_installation']?.toString(),
      quotationRemarks: rawData['quotation_remarks']?.toString(),
      createdBy: rawData['created_by']?.toString(),
      createdAt: rawData['created_at']?.toString(),
      updatedAt: rawData['updated_at']?.toString(),
      updatedBy: rawData['updated_by']?.toString(),
      subs: subsList,
      productImageBaseUrl: productBase,
      noImageUrl: noImg,
    );
  }

  List<String> get floorNames {
    final seen = <String>{};
    final result = <String>[];
    for (final sub in subs) {
      final floor = sub.floorName?.trim();
      if (floor != null && floor.isNotEmpty && seen.add(floor)) {
        result.add(floor);
      }
    }
    return result;
  }

  List<String> get subServiceNames {
    final seen = <String>{};
    final result = <String>[];
    for (final sub in subs) {
      final service = sub.subServiceName?.trim();
      if (service != null && service.isNotEmpty && seen.add(service)) {
        result.add(service);
      }
    }
    return result;
  }

  String? resolveProductImageUrl(String? productImage) {
    if (productImage == null || productImage.trim().isEmpty) {
      return noImageUrl;
    }
    final clean = productImage.trim();
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }
    if (productImageBaseUrl != null && productImageBaseUrl!.isNotEmpty) {
      return '$productImageBaseUrl$clean';
    }
    return noImageUrl;
  }
}
