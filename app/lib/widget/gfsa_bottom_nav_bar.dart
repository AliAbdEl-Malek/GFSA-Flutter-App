import 'package:flutter/material.dart';
import 'package:logix_app/widget/button_navigator_bar.dart';

class GfsaBottomNavBar extends StatelessWidget {
  const GfsaBottomNavBar({
    super.key,
    required this.selectedMenu,
  });

  final GfsaMenuState selectedMenu;

  @override
  Widget build(BuildContext context) {
    return CustomBottomNavBar(selectedMenu: _legacyMenuState(selectedMenu));
  }

  MenuState _legacyMenuState(GfsaMenuState menu) {
    switch (menu) {
      case GfsaMenuState.requests:
      case GfsaMenuState.create:
        return MenuState.request;
      case GfsaMenuState.tickets:
        return MenuState.tickets;
      case GfsaMenuState.users:
        return MenuState.profile;
      case GfsaMenuState.account:
        return MenuState.profile;
      case GfsaMenuState.calendar:
        return MenuState.attendance;
      case GfsaMenuState.home:
        return MenuState.home;
    }
  }
}

enum GfsaMenuState {
  home,
  calendar,
  users,
  tickets,
  requests,
  create,
  account,
}
