/// Outside a browser there is no history to go back in.
bool browserBack() => false;

Future<String?> browserGet(String url) async => null;

Future<bool> browserDownload(String url) async => false;

/// Only a browser tells how the device leans.
void browserTilt(void Function(double gamma) on) {}
