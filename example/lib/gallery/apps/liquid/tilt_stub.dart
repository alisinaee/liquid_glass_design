/// Outside a browser nothing tells how the device leans.
bool get tiltNeedsAsk => false;

Future<bool> askTilt() async => false;

void Function() listenTilt(void Function(double x, double y) on) => () {};
