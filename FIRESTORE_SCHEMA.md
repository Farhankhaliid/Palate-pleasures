# Cloud Firestore & Storage Schema — Nakhla & Co.

All monetary values are stored in **PKR** (integer rupees `int` to avoid floating-point rounding drift). Timestamps use Firestore `Timestamp` (`serverTimestamp()` on writes).

---

## 1. Core Identity & Access Collections

| Collection | Document ID | Key Fields |
|---|---|---|
| `users` | `uid` | `email`, `displayName`, `phone`, `whatsapp`, `role` (`customer`, `staff`, `manager`, `admin`), `isActive`, `photoUrl`, `createdAt`, `updatedAt` |
| `roles` | `roleId` | `name`, `permissions` (`List<String>`), `description`, `updatedAt` |
| `staff` | `uid` | `userId`, `name`, `email`, `roleId`, `permissions`, `department`, `isActive`, `createdAt` |
| `addresses` | `addressId` | `userId`, `label`, `recipientName`, `phone`, `whatsapp`, `city`, `area`, `streetAddress`, `postalCode`, `instructions`, `isDefault`, `createdAt` |
| `auditLogs` | `logId` | `actorUid`, `actorRole`, `action`, `resourceType`, `resourceId`, `before`, `after`, `createdAt` |

---

## 2. Catalog, Variants & Custom Box Collections

| Collection | Document ID | Key Fields |
|---|---|---|
| `categories` | `categoryId` | `name`, `slug`, `description`, `imageUrl`, `storagePath`, `displayOrder`, `isActive`, `createdAt`, `updatedAt` |
| `collections` | `collectionId` | `name`, `slug`, `description`, `bannerUrl`, `displayOrder`, `isFeatured`, `isActive`, `createdAt` |
| `flavours` | `flavourId` | `name`, `slug`, `shortDescription`, `imageUrl`, `pricePerPiecePkr`, `costPerPiecePkr`, `allergens`, `ingredients`, `caloriesPerPiece`, `isNew`, `isAvailable`, `stockPieces`, `displayOrder` |
| `products` | `productId` | `title`, `slug`, `shortDescription`, `description`, `categoryId`, `collectionIds` (`List<String>`), `productType` (`dates`, `granola`, `seeds`, `gift_box`, `bundle`, `custom_box`), `regularPricePkr`, `salePricePkr`, `sku`, `images` (`List<{url, storagePath, alt}>`), `videoUrl`, `ingredients`, `allergens`, `nutritionFacts`, `storageInfo`, `shelfLife`, `ratingAverage`, `ratingCount`, `isPublished`, `isFeatured`, `isBestseller`, `bestsellerRank`, `allowCod`, `seo` (`{title, description, keywords}`), `createdAt`, `updatedAt` |
| `productVariants` | `variantId` | `productId`, `title`, `sku`, `boxSize`, `flavourId`, `weightGrams`, `regularPricePkr`, `salePricePkr`, `costPricePkr`, `imageUrl`, `isActive`, `displayOrder` |
| `boxConfigurations` | `configId` | `name`, `slug`, `description`, `capacity` (e.g., `6`, `12`, `20`, `24`), `basePricePkr`, `packagingOptions` (`List<{id, name, extraCostPkr, imageUrl}>`), `customizationFeePkr`, `minFlavours`, `maxFlavours`, `minQtyPerFlavour`, `maxQtyPerFlavour`, `allowedFlavourIds`, `allowCod`, `isActive`, `displayOrder` |
| `bundles` | `bundleId` | `title`, `slug`, `description`, `imageUrl`, `items` (`List<{productId, variantId, quantity}>`), `regularTotalPkr`, `bundlePricePkr`, `isFeatured`, `isActive`, `displayOrder` |

---

## 3. Shopping, Orders, Payments & Shipping

| Collection | Document ID | Key Fields |
|---|---|---|
| `carts` | `userId` or `guestId` | `userId`, `items` (`List<CartItemSnapshot>` including `customBoxConfig`), `couponCode`, `updatedAt` |
| `wishlists` | `userId` | `productIds` (`List<String>`), `updatedAt` |
| `orders` | `orderId` (`NK-YYYYMMDD-XXXX`) | `orderNumber`, `userId` (nullable for guest), `idempotencyKey`, `customer` (`{name, email, phone, whatsapp}`), `shippingAddress`, `items` (denormalized snapshots of product/variant/customBox/unitPrice/unitCost/qty), `subtotalPkr`, `discountPkr`, `couponCode`, `deliveryFeePkr`, `prepaidDiscountPkr`, `totalPkr`, `paymentMethod` (`cod`, `bank_transfer`, `easypaisa`, `jazzcash`, `online`), `paymentStatus` (`pending`, `receipt_uploaded`, `verified`, `failed`, `refunded`), `orderStatus` (`pending`, `confirmed`, `processing`, `preparing`, `packed`, `shipped`, `delivered`, `completed`, `cancelled`, `failed_delivery`, `returned`, `refunded`), `statusHistory` (`List<{status, note, actorUid, timestamp}>`), `courier`, `trackingNumber`, `adminNotes`, `createdAt`, `updatedAt` |
| `payments` | `paymentId` | `orderId`, `userId`, `method`, `amountPkr`, `status`, `receiptUrl`, `receiptStoragePath`, `transactionRef`, `verifiedBy`, `verifiedAt`, `refundAmountPkr`, `refundReason`, `createdAt` |
| `shipments` | `shipmentId` | `orderId`, `courier`, `trackingNumber`, `courierCostPkr`, `city`, `status`, `dispatchedAt`, `deliveredAt`, `updatedAt` |
| `coupons` | `couponCode` (uppercase) | `code`, `type` (`percentage`, `fixed`), `value`, `minOrderPkr`, `maxDiscountPkr`, `usageLimit`, `usedCount`, `perUserLimit`, `startsAt`, `expiresAt`, `isActive`, `applicableCategoryIds` |
| `promotions` | `promoId` | `title`, `type` (`prepaid_discount`, `flash_sale`, `bundle_deal`), `discountPercent`, `isActive`, `startsAt`, `endsAt` |

---

## 4. Inventory, Production & Financial Operations

| Collection | Document ID | Key Fields |
|---|---|---|
| `inventory` | `variantId` (or `flavourId`) | `entityType` (`variant`, `flavour`), `productId`, `sku`, `availableStock`, `reservedStock`, `soldQuantity`, `lowStockThreshold`, `updatedAt` |
| `inventoryTransactions` | `txnId` | `inventoryId`, `type` (`restock`, `reserve`, `release`, `sale`, `adjustment`, `return`), `quantityDelta`, `orderId`, `reason`, `actorUid`, `createdAt` |
| `productionBatches` | `batchId` | `batchCode`, `productId`, `flavourId`, `quantityProduced`, `ingredientCostPkr`, `packagingCostPkr`, `laborCostPkr`, `totalCostPkr`, `producedAt`, `expiresAt`, `notes`, `createdBy` |
| `ingredients` | `ingredientId` | `name`, `unit`, `stockQuantity`, `unitCostPkr`, `reorderLevel`, `supplier`, `updatedAt` |
| `expenses` | `expenseId` | `category` (`ingredients`, `packaging`, `courier`, `marketing`, `operations`, `utilities`, `salaries`, `other`), `title`, `amountPkr`, `date`, `notes`, `receiptUrl`, `createdBy`, `createdAt` |

---

## 5. Gifting Enquiries, Reviews & CMS

| Collection | Document ID | Key Fields |
|---|---|---|
| `corporateEnquiries` | `enquiryId` | `companyName`, `contactPerson`, `phone`, `email`, `quantity`, `budgetPkr`, `boxType`, `logoUrl`, `logoStoragePath`, `customBranding`, `deliveryCity`, `requiredDate`, `notes`, `status` (`new`, `contacted`, `quoted`, `approved`, `in_production`, `dispatched`, `completed`), `quotedAmountPkr`, `adminNotes`, `createdAt`, `updatedAt` |
| `weddingEnquiries` | `enquiryId` | `customerName`, `phone`, `email`, `eventType` (`nikah`, `mehndi`, `barat`, `walima`, `other`), `eventDate`, `quantity`, `budgetPkr`, `packaging`, `theme`, `ribbonColor`, `customMessage`, `deliveryCity`, `pouchConfig`, `status`, `quotedAmountPkr`, `adminNotes`, `createdAt`, `updatedAt` |
| `reviews` | `reviewId` | `productId`, `orderId`, `userId`, `authorName`, `rating` (`1..5`), `title`, `comment`, `isVerifiedPurchase`, `isApproved`, `createdAt` |
| `testimonials` | `testimonialId` | `authorName`, `city`, `quote`, `videoUrl`, `thumbnailUrl`, `linkedProductSlug`, `ctaLabel`, `displayOrder`, `isActive` |
| `banners` | `bannerId` | `placement` (`announcement`, `hero`, `promo`), `title`, `subtitle`, `ctaText`, `ctaRoute`, `imageUrl`, `isActive`, `displayOrder` |
| `homepageSections` | `sectionId` | `type`, `title`, `subtitle`, `kicker`, `isVisible`, `displayOrder`, `config` (`Map<String, dynamic>`), `updatedAt` |
| `pages` | `slug` | `title`, `bodyMarkdown`, `seoTitle`, `seoDescription`, `isPublished`, `updatedAt` |
| `faqs` | `faqId` | `question`, `answer`, `category`, `displayOrder`, `isActive` |
| `notifications` | `notificationId` | `userId`, `targetRole`, `title`, `body`, `type`, `referenceId`, `isRead`, `createdAt` |
| `businessSettings` | `main` | `brandName`, `tagline`, `currency`, `supportEmail`, `supportPhone`, `whatsappNumber`, `deliveryFeeStandardPkr`, `freeDeliveryThresholdPkr`, `prepaidDiscountPercent`, `codMaxOrderPkr`, `bankAccounts` (`List<Map>`), `easypaisaNumber`, `jazzcashNumber`, `deliverySlaLahore`, `deliverySlaOtherCities`, `foodAuthorityLicense`, `halalCertification`, `socialLinks` |

---

## 6. Composite Indexes (`firestore.indexes.json`)
- `products`: `(isPublished ASC, categoryId ASC, createdAt DESC)`
- `products`: `(isPublished ASC, isBestseller ASC, bestsellerRank ASC)`
- `products`: `(isPublished ASC, collectionIds ARRAY_CONTAINS, createdAt DESC)`
- `orders`: `(userId ASC, createdAt DESC)`
- `orders`: `(orderStatus ASC, createdAt DESC)`
- `reviews`: `(productId ASC, isApproved ASC, createdAt DESC)`
- `inventoryTransactions`: `(inventoryId ASC, createdAt DESC)`

---

## 7. Firebase Storage Paths (`storage.rules`)
- `public/products/{productId}/{filename}` — Public read, Admin/Staff write (max 5 MB, image/*)
- `public/categories/{categoryId}/{filename}` — Public read, Admin/Staff write
- `public/cms/{section}/{filename}` — Public read, Admin/Staff write
- `enquiries/corporate/{enquiryId}/{filename}` — Authenticated/creator upload, Admin read
- `receipts/{orderId}/{filename}` — Order owner/guest upload with token, Admin read (max 5 MB, image/* or pdf)
