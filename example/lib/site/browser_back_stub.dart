/// Outside a browser there is no history to go back in.
bool browserBack() => false;

Future<String?> browserGet(String url) async => null;

Future<bool> browserDownload(String url) async => false;
