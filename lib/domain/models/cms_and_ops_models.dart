class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.productId,
    required this.authorName,
    required this.city,
    required this.rating,
    required this.title,
    required this.comment,
    required this.createdAt,
    this.isVerifiedPurchase = true,
    this.isApproved = true,
  });

  final String id;
  final String productId;
  final String authorName;
  final String city;
  final int rating;
  final String title;
  final String comment;
  final DateTime createdAt;
  final bool isVerifiedPurchase;
  final bool isApproved;

  ReviewModel copyWith({bool? isApproved}) => ReviewModel(
    id: id,
    productId: productId,
    authorName: authorName,
    city: city,
    rating: rating,
    title: title,
    comment: comment,
    createdAt: createdAt,
    isVerifiedPurchase: isVerifiedPurchase,
    isApproved: isApproved ?? this.isApproved,
  );
}

class VideoTestimonialModel {
  const VideoTestimonialModel({
    required this.id,
    required this.authorName,
    required this.city,
    required this.quote,
    required this.ctaLabel,
    required this.ctaRoute,
    required this.accentHex,
    this.durationLabel = '0:38',
    this.isActive = true,
  });

  final String id;
  final String authorName;
  final String city;
  final String quote;
  final String ctaLabel;
  final String ctaRoute;
  final int accentHex;
  final String durationLabel;
  final bool isActive;
}

class FaqModel {
  const FaqModel({
    required this.id,
    required this.question,
    required this.answer,
    this.category = 'General',
    this.isActive = true,
  });

  final String id;
  final String question;
  final String answer;
  final String category;
  final bool isActive;
}

enum EnquiryStatus {
  newEnquiry('New'),
  contacted('Contacted'),
  quoted('Quoted'),
  approved('Approved'),
  inProduction('In Production'),
  dispatched('Dispatched'),
  completed('Completed');

  const EnquiryStatus(this.label);
  final String label;
}

class CorporateEnquiryModel {
  const CorporateEnquiryModel({
    required this.id,
    required this.companyName,
    required this.contactPerson,
    required this.phone,
    required this.email,
    required this.quantity,
    required this.budgetPkr,
    required this.boxType,
    required this.deliveryCity,
    required this.requiredDate,
    required this.createdAt,
    this.logoFileName = '',
    this.customBranding = true,
    this.notes = '',
    this.status = EnquiryStatus.newEnquiry,
    this.quotedAmountPkr,
    this.adminNotes = '',
  });

  final String id;
  final String companyName;
  final String contactPerson;
  final String phone;
  final String email;
  final int quantity;
  final int budgetPkr;
  final String boxType;
  final String logoFileName;
  final bool customBranding;
  final String deliveryCity;
  final String requiredDate;
  final String notes;
  final EnquiryStatus status;
  final int? quotedAmountPkr;
  final String adminNotes;
  final DateTime createdAt;

  CorporateEnquiryModel copyWith({
    EnquiryStatus? status,
    int? quotedAmountPkr,
    String? adminNotes,
  }) {
    return CorporateEnquiryModel(
      id: id,
      companyName: companyName,
      contactPerson: contactPerson,
      phone: phone,
      email: email,
      quantity: quantity,
      budgetPkr: budgetPkr,
      boxType: boxType,
      logoFileName: logoFileName,
      customBranding: customBranding,
      deliveryCity: deliveryCity,
      requiredDate: requiredDate,
      notes: notes,
      status: status ?? this.status,
      quotedAmountPkr: quotedAmountPkr ?? this.quotedAmountPkr,
      adminNotes: adminNotes ?? this.adminNotes,
      createdAt: createdAt,
    );
  }
}

class WeddingEnquiryModel {
  const WeddingEnquiryModel({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.eventType,
    required this.eventDate,
    required this.quantity,
    required this.budgetPkr,
    required this.packaging,
    required this.theme,
    required this.deliveryCity,
    required this.createdAt,
    this.customMessage = '',
    this.status = EnquiryStatus.newEnquiry,
    this.quotedAmountPkr,
    this.adminNotes = '',
  });

  final String id;
  final String customerName;
  final String phone;
  final String eventType;
  final String eventDate;
  final int quantity;
  final int budgetPkr;
  final String packaging;
  final String theme;
  final String customMessage;
  final String deliveryCity;
  final EnquiryStatus status;
  final int? quotedAmountPkr;
  final String adminNotes;
  final DateTime createdAt;

  WeddingEnquiryModel copyWith({
    EnquiryStatus? status,
    int? quotedAmountPkr,
    String? adminNotes,
  }) {
    return WeddingEnquiryModel(
      id: id,
      customerName: customerName,
      phone: phone,
      eventType: eventType,
      eventDate: eventDate,
      quantity: quantity,
      budgetPkr: budgetPkr,
      packaging: packaging,
      theme: theme,
      customMessage: customMessage,
      deliveryCity: deliveryCity,
      status: status ?? this.status,
      quotedAmountPkr: quotedAmountPkr ?? this.quotedAmountPkr,
      adminNotes: adminNotes ?? this.adminNotes,
      createdAt: createdAt,
    );
  }
}

class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.category,
    required this.title,
    required this.amountPkr,
    required this.date,
    this.notes = '',
  });

  final String id;
  final String category;
  final String title;
  final int amountPkr;
  final DateTime date;
  final String notes;
}

class ProductionBatchModel {
  const ProductionBatchModel({
    required this.id,
    required this.batchCode,
    required this.productTitle,
    required this.quantityProduced,
    required this.ingredientCostPkr,
    required this.packagingCostPkr,
    required this.laborCostPkr,
    required this.producedAt,
    required this.expiresAt,
  });

  final String id;
  final String batchCode;
  final String productTitle;
  final int quantityProduced;
  final int ingredientCostPkr;
  final int packagingCostPkr;
  final int laborCostPkr;
  final DateTime producedAt;
  final DateTime expiresAt;

  int get totalCostPkr => ingredientCostPkr + packagingCostPkr + laborCostPkr;
}

class BusinessSettingsModel {
  const BusinessSettingsModel({
    required this.brandName,
    required this.announcementText,
    required this.heroKicker,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.brandStoryTitle,
    required this.brandStoryBody,
    required this.supportEmail,
    required this.whatsappNumber,
    required this.deliveryFeeStandardPkr,
    required this.freeDeliveryThresholdPkr,
    required this.prepaidDiscountPercent,
    required this.codMaxOrderPkr,
    required this.bankAccountDetails,
    required this.easypaisaNumber,
    required this.jazzcashNumber,
  });

  final String brandName;
  final String announcementText;
  final String heroKicker;
  final String heroTitle;
  final String heroSubtitle;
  final String brandStoryTitle;
  final String brandStoryBody;
  final String supportEmail;
  final String whatsappNumber;
  final int deliveryFeeStandardPkr;
  final int freeDeliveryThresholdPkr;
  final int prepaidDiscountPercent;
  final int codMaxOrderPkr;
  final String bankAccountDetails;
  final String easypaisaNumber;
  final String jazzcashNumber;

  BusinessSettingsModel copyWith({
    String? announcementText,
    String? heroKicker,
    String? heroTitle,
    String? heroSubtitle,
    String? brandStoryTitle,
    String? brandStoryBody,
    String? supportEmail,
    String? whatsappNumber,
    int? deliveryFeeStandardPkr,
    int? freeDeliveryThresholdPkr,
    int? prepaidDiscountPercent,
    int? codMaxOrderPkr,
    String? bankAccountDetails,
    String? easypaisaNumber,
    String? jazzcashNumber,
  }) {
    return BusinessSettingsModel(
      brandName: brandName,
      announcementText: announcementText ?? this.announcementText,
      heroKicker: heroKicker ?? this.heroKicker,
      heroTitle: heroTitle ?? this.heroTitle,
      heroSubtitle: heroSubtitle ?? this.heroSubtitle,
      brandStoryTitle: brandStoryTitle ?? this.brandStoryTitle,
      brandStoryBody: brandStoryBody ?? this.brandStoryBody,
      supportEmail: supportEmail ?? this.supportEmail,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      deliveryFeeStandardPkr:
          deliveryFeeStandardPkr ?? this.deliveryFeeStandardPkr,
      freeDeliveryThresholdPkr:
          freeDeliveryThresholdPkr ?? this.freeDeliveryThresholdPkr,
      prepaidDiscountPercent:
          prepaidDiscountPercent ?? this.prepaidDiscountPercent,
      codMaxOrderPkr: codMaxOrderPkr ?? this.codMaxOrderPkr,
      bankAccountDetails: bankAccountDetails ?? this.bankAccountDetails,
      easypaisaNumber: easypaisaNumber ?? this.easypaisaNumber,
      jazzcashNumber: jazzcashNumber ?? this.jazzcashNumber,
    );
  }
}
