import 'package:flutter/material.dart';

import 'ecommerce_home_page.dart';

class DeliveryShowcasePage extends StatelessWidget {
  const DeliveryShowcasePage({super.key, this.showBottomNav = true});

  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return const EcommerceHomePage();
  }
}

