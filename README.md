<!--
This README describes the package. If you publish this package to pub.dev,
this README's contents appear on the landing page for your package.

For information about how to write a good package README, see the guide for
[writing package pages](https://dart.dev/tools/pub/writing-package-pages).

For general information about developing packages, see the Dart guide for
[creating packages](https://dart.dev/guides/libraries/create-packages)
and the Flutter guide for
[developing packages and plugins](https://flutter.dev/to/develop-packages).
-->

TODO: Put a short description of the package here that helps potential users
know whether this package might be useful for them.

## Features

TODO: List what your package can do. Maybe include images, gifs, or videos.

## Getting started

### 호스트 앱(본제품 프로젝트)에서 빌드할 때

이 패키지의 `lib`가 `package:lottie/lottie.dart`를 직접 import합니다.  
일부 환경에서는 path/git 의존성만으로 **전이(transitive) 의존성 `lottie`가 앱 쪽 해석에 안 붙어**  
`Couldn't resolve the package 'lottie'` 가 날 수 있습니다.

**해결:** 본제품 앱의 `pubspec.yaml`에 아래를 **직접** 넣은 뒤 `flutter pub get` 하세요.

```yaml
dependencies:
  lottie: ^3.3.3
```

이 저장소 안에서 돌리는 샘플 앱은 `example/`이며, 여기에도 동일하게 선언해 두었습니다.

TODO: List prerequisites and provide or point to information on how to
start using the package.

## Usage

TODO: Include short and useful examples for package users. Add longer examples
to `/example` folder.

```dart
const like = 'sample';
```

## Additional information

TODO: Tell users more about the package: where to find more information, how to
contribute to the package, how to file issues, what response they can expect
from the package authors, and more.
