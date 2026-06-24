import 'dart:io';
import 'dart:convert';

void main() {
  // A 1x1 transparent PNG base64 encoded
  const String base64Png = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAACklEQVR4nGMAAQAABQABDQottAAAAABJRU5ErkJggg==";
  final bytes = base64Decode(base64Png);
  File('assets/transparent.png').writeAsBytesSync(bytes);
  print('assets/transparent.png created');
}
