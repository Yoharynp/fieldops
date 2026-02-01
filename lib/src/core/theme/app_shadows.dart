import 'package:flutter/material.dart';


class AppShadows {
  static const BoxShadow sm = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 4,
    offset: Offset(0, 1),
  );

  static const BoxShadow md = BoxShadow(
    color: Color(0x0F000000),
    blurRadius: 8,
    offset: Offset(0, 4),
  );

  static const BoxShadow lg = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 16,
    offset: Offset(0, 8),
  );


  static BoxShadow fab = const BoxShadow(
    color: Color.fromRGBO(37, 99, 235, 0.3),
    blurRadius: 25,
    offset: Offset(0, 10),
  );
}
