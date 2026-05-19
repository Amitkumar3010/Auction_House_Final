class UserModel {
  final String id;
  final String userName;
  final String email;
  final String? address;
  final String? phone;
  final String role;
  final String? profileImageUrl;
  final double unpaidCommission;
  final int auctionWon;
  final double moneySpent;
  final PaymentMethods? paymentMethods;

  UserModel({
    required this.id,
    required this.userName,
    required this.email,
    this.address,
    this.phone,
    required this.role,
    this.profileImageUrl,
    this.unpaidCommission = 0,
    this.auctionWon = 0,
    this.moneySpent = 0,
    this.paymentMethods,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? '',
      userName: json['userName'] ?? '',
      email: json['email'] ?? '',
      address: json['address'],
      phone: json['phone'],
      role: json['role'] ?? '',
      profileImageUrl: json['profileImage']?['url'],
      unpaidCommission: (json['unpaidCommission'] ?? 0).toDouble(),
      auctionWon: json['auctionWon'] ?? 0,
      moneySpent: (json['monneySpent'] ?? 0).toDouble(),
      paymentMethods: json['PaymentMethods'] != null
          ? PaymentMethods.fromJson(json['PaymentMethods'])
          : null,
    );
  }
}

class PaymentMethods {
  final BankTransfer? bankTransfer;
  final String? upiId;
  final String? paypalId;

  PaymentMethods({this.bankTransfer, this.upiId, this.paypalId});

  factory PaymentMethods.fromJson(Map<String, dynamic> json) {
    return PaymentMethods(
      bankTransfer: json['bankTransfar'] != null
          ? BankTransfer.fromJson(json['bankTransfar'])
          : null,
      upiId: json['UpiId']?['upiId'],
      paypalId: json['paypal']?['paypalId'],
    );
  }
}

class BankTransfer {
  final String? bankAccountNumber;
  final String? bankAccountName;
  final String? bankName;

  BankTransfer({this.bankAccountNumber, this.bankAccountName, this.bankName});

  factory BankTransfer.fromJson(Map<String, dynamic> json) {
    return BankTransfer(
      bankAccountNumber: json['bankAccountNumber'],
      bankAccountName: json['bankAccountName'],
      bankName: json['bankName'],
    );
  }
}
