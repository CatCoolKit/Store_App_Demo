import 'package:flutter/foundation.dart';

@immutable
class CustomerGroupItem {
  const CustomerGroupItem({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

