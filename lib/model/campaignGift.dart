class CampaignGift {
  final int id;
  final String reference;
  final int campaign;
  final String name;
  final Gift gift;
  final String giftCondition;
  final String giftMode;
  final int reqReceipt;
  final bool active;

  CampaignGift({
    required this.id,
    required this.reference,
    required this.campaign,
    required this.name,
    required this.gift,
    required this.giftCondition,
    required this.giftMode,
    required this.reqReceipt,
    required this.active,
  });

  factory CampaignGift.fromJson(Map<String, dynamic> json) {
    return CampaignGift(
      id: json['id'],
      reference: json['reference'],
      campaign: json['campaign'],
      name: json['name'],
      gift: Gift.fromJson(json['gift']),
      giftCondition: json['giftCondition'],
      giftMode: json['giftMode'],
      reqReceipt: json['reqReceipt'],
      active: json['active'] == 1,
    );
  }
}

class Gift {
  final int id;
  final String reference;
  final String name;
  final double price;

  Gift({
    required this.id,
    required this.reference,
    required this.name,
    required this.price,
  });

  factory Gift.fromJson(Map<String, dynamic> json) {
    return Gift(
      id: json['id'],
      reference: json['reference'],
      name: json['name'],
      price: json['price']?.toDouble() ?? 0.0, // 确保价格为双精度
    );
  }
}
