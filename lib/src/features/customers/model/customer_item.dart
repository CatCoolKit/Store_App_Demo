import 'package:flutter/foundation.dart';

@immutable
class CustomerItem {
  const CustomerItem({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.name,
    this.phone = '',
    this.debtAmount = 0,
    this.loanAmount = 0,
    this.loyaltyPoints = 0,
    this.identityNumber = '',
    this.birthDate,
    this.province = '',
    this.district = '',
    this.ward = '',
    this.address = '',
    this.email = '',
    this.note = '',
  });

  final String id;
  final String groupId;
  final String groupName;
  final String name;
  final String phone;
  final int debtAmount;
  final int loanAmount;
  final int loyaltyPoints;
  final String identityNumber;
  final DateTime? birthDate;
  final String province;
  final String district;
  final String ward;
  final String address;
  final String email;
  final String note;
}

