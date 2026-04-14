import 'package:flutter/foundation.dart';

void cprint(Object message) {
  if (kDebugMode) {
    print(message);
  }
}
