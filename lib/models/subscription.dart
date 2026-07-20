class Subscription {
  final String id;
  final String name;
  final String packageName;
  final double price;
  final int billingDate;
  final String category;
  final bool isActive;
  final int timesUsed;

  Subscription({
    String? id,
    required this.name,
    required this.packageName,
    required this.price,
    required this.billingDate,
    required this.category,
    this.isActive = true,
    this.timesUsed = 0,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'packageName': packageName,
    'price': price,
    'billingDate': billingDate,
    'category': category,
    'isActive': isActive,
    'timesUsed': timesUsed,
  };

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      Subscription(
        id: json['id']?.toString() ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: json['name'] ?? '',
        packageName: json['packageName'] ?? '',
        price: (json['price'] ?? 0).toDouble(),
        billingDate: json['billingDate'] ?? 1,
        category: json['category'] ?? '',
        isActive: json['isActive'] ?? true,
        timesUsed: json['timesUsed'] ?? 0,
      );

  Subscription copyWith({
    String? id,
    String? name,
    String? packageName,
    double? price,
    int? billingDate,
    String? category,
    bool? isActive,
    int? timesUsed,
  }) =>
      Subscription(
        id: id ?? this.id,
        name: name ?? this.name,
        packageName: packageName ?? this.packageName,
        price: price ?? this.price,
        billingDate: billingDate ?? this.billingDate,
        category: category ?? this.category,
        isActive: isActive ?? this.isActive,
        timesUsed: timesUsed ?? this.timesUsed,
      );
}
