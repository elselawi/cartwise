import 'package:flutter/widgets.dart';

enum Breakpoint { compact, medium, expanded, large }

Breakpoint breakpointFor(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 600) return Breakpoint.compact;
  if (width < 1024) return Breakpoint.medium;
  if (width < 1600) return Breakpoint.expanded;
  return Breakpoint.large;
}

bool isCompact(BuildContext context) => breakpointFor(context) == Breakpoint.compact;
bool isWide(BuildContext context) => breakpointFor(context) != Breakpoint.compact;

double contentMaxWidth(BuildContext context) {
  switch (breakpointFor(context)) {
    case Breakpoint.compact:
      return double.infinity;
    case Breakpoint.medium:
      return 720;
    case Breakpoint.expanded:
      return 1200;
    case Breakpoint.large:
      return 1400;
  }
}
