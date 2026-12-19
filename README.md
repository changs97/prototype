# 우리진료

Flutter로 만든 비대면 진료 사용성 테스트 앱입니다. [화면별 시안과 진행 순서](docs/PLAN.md)를 참고하세요. 진료 신청, 모의 전화, 처방전, 약국 선택을 마치면 **다시 시작**으로 반복합니다. 앱을 열어 둔 상태에서 진행하세요. 실제 예약이나 통신은 발생하지 않습니다.

## iPhone 실기기에서 실행하기

Xcode의 Runner 창을 닫고 프로젝트 루트에서 실행합니다. CocoaPods가 설치되어 있어야 합니다.

```sh
fvm flutter pub get
(cd ios && pod install)
open ios/Runner.xcworkspace
```

Xcode에서 왼쪽에 Runner와 Pods가 함께 보이는지 확인합니다. Runner 타깃의 Signing & Capabilities에서 본인의 Team과 자동 서명을 선택합니다. 아이폰에서 개발자 모드를 켜고 Mac을 신뢰한 뒤 상단 실행 대상으로 아이폰을 선택합니다. 디버거 없이 열려면 Product → Scheme → Edit Scheme → Run → Build Configuration에서 Release를 선택하고 실행합니다.

`Module 'audioplayers_darwin' not found` 오류가 나면 위 명령으로 플러그인을 복원하고 **Runner.xcworkspace**를 여세요. Runner.xcodeproj만 열면 Pods가 연결되지 않습니다.

## Android APK 만들기

프로젝트 루트에서 실행합니다. 검수 환경은 Flutter 3.38.5, Dart 3.10.4, JDK 17 호환 환경입니다. 시스템 Flutter가 Dart 3.7.2를 사용하면 의존성 해결 단계에서 실패합니다. 이때 아래처럼 FVM을 사용하세요. `.fvmrc`의 stable 버전은 시간이 지나면 바뀔 수 있습니다.

```sh
fvm install
fvm flutter --version
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter build apk --release
bash tool/verify_apk.sh
```

- 전달할 파일은 `build/app/outputs/flutter-apk/app-release.apk`입니다. 여러 기기에 하나만 보낼 때는 위 명령으로 범용 APK를 만드세요. 기기 실행 후에는 한 종류의 CPU만 포함된 파일로 바뀔 수 있으니 전달 직전에 다시 빌드하고 검증합니다.
- 검증 스크립트는 macOS 기준입니다. SDK 위치는 `ANDROID_HOME`, 빌드 도구는 `BUILD_TOOLS_VERSION`으로 지정합니다. 기본값은 각각 `~/Library/Android/sdk`, `36.0.0`입니다. 마지막에 출력되는 SHA-256을 배포 기록에 남기세요.
- 현재 버전은 `1.0.0+7`입니다. 업데이트마다 pubspec.yaml의 + 뒤 숫자를 올리세요. 같은 앱을 덮어쓰려면 패키지 ID와 서명 키를 유지해야 합니다. 현재 release 빌드는 이 개발 환경의 **디버그 키**로 서명합니다. 장기 배포 전 전용 키를 설정하고 안전하게 백업하세요. 서명이 달라 기존 앱 삭제가 필요할 경우 로컬 데이터가 사라집니다. [Flutter 서명 설정](https://docs.flutter.dev/deployment/android#sign-the-app)

## 현재 Android 배포본

[우리진료 APK 다운로드](https://raw.githubusercontent.com/changs97/prototype/apk/woori-release.apk) · [SHA-256](https://raw.githubusercontent.com/changs97/prototype/apk/woori-release.apk.sha256)

현재 공개 파일은 별도의 [apk 브랜치](https://github.com/changs97/prototype/tree/apk)에 있습니다. 같은 링크를 유지하려면 이 브랜치에서 APK와 해시 파일을 함께 교체하세요. 아래 Releases 방식은 별도 배포 방법입니다.

## 무료 다운로드 링크 선택

**초대받은 참여자만 사용하는 경우 Firebase App Distribution을 권장합니다.** [무료 서비스](https://firebase.google.com/products/app-distribution)이며 참여자는 Google 계정으로 초대를 수락합니다.

1. Firebase 콘솔에서 프로젝트를 만들고 Android 앱 ID `com.changs.prototype.prototype`를 등록합니다.
2. App Distribution에서 APK를 올리고 참여자 이메일 또는 그룹을 지정한 뒤 배포합니다. 참여자는 초대 메일에서 수락하고 해당 계정으로 테스트 페이지를 열어 APK를 받습니다.
3. [공식 배포 안내](https://firebase.google.com/docs/app-distribution/android/distribute-console)에 따르면 초대 수락 기한은 30일, 빌드 제공 기간은 150일입니다. 초대가 만료되면 다시 보내고 장기 연구는 빌드를 갱신하세요.

**로그인 없이 같은 주소로 계속 제공해야 하고 공개해도 되는 경우 GitHub Free의 공개 저장소와 Releases를 사용합니다.** 누구나 APK에서 음성·이미지·예시 데이터를 꺼낼 수 있으므로 공개 권한을 먼저 확인하세요.

1. 배포 전용 공개 저장소에 README만 생성합니다. 프로젝트 소스, 키, 비밀번호는 올리지 않습니다.
2. Releases → Draft a new release에서 새 태그(예: v1.0.0-3)를 만들고 APK 이름을 `woori-release.apk`로 변경해 첨부합니다. SHA-256과 버전을 본문에 넣고 정식 최신 릴리스로 게시합니다.
3. [GitHub 고정 링크 규칙](https://docs.github.com/en/repositories/releasing-projects-on-github/linking-to-releases)에 따라 아래 OWNER와 REPO를 교체합니다. 이후에도 첨부 파일명과 대소문자를 유지합니다.

```text
https://github.com/OWNER/REPO/releases/latest/download/woori-release.apk
https://github.com/OWNER/REPO/releases/latest
```

첫 주소는 다운로드용, 두 번째는 버전과 해시 확인용입니다. 동일한 실험 버전이 필요하면 해당 태그의 첨부 파일 링크를 복사하세요. 비공개 전환, 파일 삭제, 새 릴리스의 파일명 변경으로 링크가 끊길 수 있습니다.

### 전달 전 확인

- 공개 링크는 로그아웃한 시크릿 창에서, 초대 링크는 참여자 권한으로 확인하세요. 메신저 안에서 다운로드가 시작되지 않으면 기본 브라우저에서 배포 페이지를 여세요. 404는 공개 범위와 파일명, 접근 거부는 초대 계정을 확인합니다.
- 다운로드와 설치는 별개입니다. 모든 기기에서 차단되지 않는 링크는 보장할 수 없습니다. Android에서 출처별 설치 허용을 요청할 수 있습니다. 배포자와 파일을 확인하고 [Play Protect](https://support.google.com/android/answer/2812853?hl=ko) 경고나 조직 정책으로 차단되면 우회하지 말고 관리자에게 문의하세요.

## 아이콘과 스플래시 변경

[아이콘 미리보기](docs/branding/icon.png) · [스플래시 미리보기](docs/branding/splash.png)

macOS에서 [tool/brand.swift](tool/brand.swift)의 `symbol`은 공통 심볼, `icon`과 `legacy`는 아이콘 배치, `splash`는 시작 이미지와 이름을 그립니다. 원하는 부분을 수정하고 루트에서 `swift tool/brand.swift` 실행 후 APK를 재빌드합니다. 앱 이름은 스크립트 안의 우리진료와 Android의 values/brand.xml, lib/main.dart, ios/Runner/Info.plist, web/index.html, web/manifest.json도 함께 확인합니다.

직접 PNG를 교체할 때는 아래 파일명과 픽셀 크기를 유지하세요. 생성기를 다시 실행하면 직접 교체한 이미지가 덮어써집니다.

- Android 기준 폴더는 `android/app/src/main/res/`입니다. mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi 순으로 기본 크기의 1, 1.5, 2, 3, 4배를 준비합니다.
- `mipmap-*/ic_launcher.png`는 48dp 기본 아이콘입니다. Android 9~12는 적응형 아이콘을 사용하므로 `drawable-*/clinic_foreground.png`(108dp 투명 배경)도 꼭 교체하세요. 배경색은 values/brand.xml에서 변경합니다. 테마용 단색 이미지는 clinic_mono.png입니다. mipmap-anydpi-v26과 v33의 ic_launcher.xml이 이를 연결합니다.
- `drawable-*/clinic_splash.png`는 288dp입니다. Android 12에서 원형으로 잘릴 수 있으므로 중요한 요소를 중앙에 모으세요. 9~11은 drawable 및 drawable-v21의 launch_background.xml, 12 이상은 values-v31과 values-night-v31의 styles.xml에서 시작 화면을 설정합니다. ic_clinic_notice.png는 별도 알림 아이콘입니다.
- iOS는 `ios/Runner/Assets.xcassets/`의 AppIcon.appiconset과 LaunchImage.imageset(288, 576, 864px)을 교체합니다. 위치는 Base.lproj/LaunchScreen.storyboard에서 조절합니다. 웹은 web/icons, web/favicon.png, web/splash.png를 사용합니다.

## 파일별 수정 위치

아래 Dart 경로는 lib/ 기준입니다.

| 파일 | 담당 |
|---|---|
| main.dart | 앱 이름, 기본 테마, 시작 페이지 |
| theme/design.dart | 공통 색과 글자 스타일 |
| models/clinic.dart | 진료 과목, 병원, 의사, 전문의, 약국 데이터 |
| pages/home/home_page.dart | 홈 스크롤과 하단 내비게이션, 진료·알림·약국 진행 상태와 초기화 |
| pages/home/widgets/home_cards.dart | 홈 배너, 신청 버튼, 과목 그리드, 병원 탭과 카드 |
| pages/home/widgets/notice_banner.dart | 앱 내부 알림 카드 |
| pages/consultation/consultation_page.dart | 과목·증상 입력, 의사 선택, 진료 신청 요약 |
| pages/call/incoming_call_page.dart | 수신·응답·종료 화면과 앱 상태에 따른 통화 처리 |
| pages/pharmacy/prescription_page.dart | 진료 알림에서 처방전 확인 및 약국 선택으로 이동 |
| widgets/region_sheet.dart | 직접 선택 시 지역 선택 및 동작구 필터 |
| pages/pharmacy/pharmacy_page.dart | 처방전과 약국 선택·전송 단계 |
| pages/complete/final_page.dart | 테스트 완료 문구와 다시 시작 |
| services/notifications.dart | 로컬 알림 권한, 문구, 표시와 탭 처리 |
| services/consultation_audio.dart | 응답 시 assets/audio/consultation.wav 재생과 종료 |
| services/call_vibration.dart | 수신 진동 시작과 중지 |
| widgets/flow.dart | 공통 단계 화면, 선택 목록, 상세 시트와 선택 버튼 전환 |
| widgets/assets.dart | SVG 목록, icons와 images의 1·2·3배 PNG 표시 |
| widgets/centered_label.dart | 버튼과 탭의 한 줄 텍스트 중앙 정렬 |
| widgets/toast.dart | 미구현 기능 안내 |

| 프로젝트 루트 기준 | 담당 |
|---|---|
| pubspec.yaml / pubspec.lock | 앱 버전·패키지·폰트·자산 선언 / 의존성 버전 고정 |
| .fvmrc / analysis_options.yaml | Flutter 채널 / 정적 분석 규칙 |
| android/app/build.gradle.kts | 앱 ID, SDK 범위, 서명과 Java 호환 설정 |
| android/app/src/main/AndroidManifest.xml | 알림·진동 권한, 시작 액티비티와 키보드 처리 |
| [MainActivity.kt](android/app/src/main/kotlin/com/changs/prototype/prototype/MainActivity.kt) | Android 9~11 Vibrator, 12 이상 VibratorManager, 진동 패턴과 일시 정지 처리 |
| android/app/src/main/res/raw/clinic_keep.xml | 릴리스에서 알림 아이콘 제거 방지 |
| tool/verify_apk.sh | APK의 SDK, CPU, 권한, 서명 확인과 해시 출력 |
| test/widget_test.dart | 주요 진료·약국 경로 및 완료 문구 |
| test/scenario_test.dart | 과목별 표시와 반복 진행, 알림 예외 |
| test/home_alignment_test.dart | 실제 폰트로 홈 탭과 버튼 정렬·패딩 검사 |
| test/responsive_flow_test.dart | 화면 크기·글자 배율·키보드·시트 전환과 하단 여백 |
| test/call_vibration_test.dart | 진동 시작·중지 채널 호출 |

## 검수 범위

- 16개 화면 조건에서 320×480부터 1024×1366까지 가로 화면, 글자 배율 최대 2배, 하단 시스템 영역 최대 48을 포함합니다. 의사·약국 시트는 300ms 동안 열리고 마지막 120ms에 버튼이 나타납니다. 하단 안전 영역 위로 20을 더 확보합니다.
- APK는 minSdk 24이며 Android 9, 10, 11, 12, 12L(API 28~32) 각각의 서명을 검사합니다. 프로젝트 테스트에서는 OS 알림·음성·진동을 대역으로 검증합니다. 기기별 실행 결과는 별도 확인이 필요합니다.
- 기기 검수 시 첫 실행 스플래시, 제스처와 3버튼 내비게이션, 키보드 닫기, 두 시트 선택·취소, 수신 중 백그라운드 전환, 응답 시 진동 종료와 음성, 알림 허용·차단, 다시 시작 후 두 번째 진행을 확인하세요. 통화 종료와 약국 전송 확인 직후 홈 버튼으로 나가서 예약 알림을 확인하세요. Android의 정확한 알람 권한이 없으면 전달이 지연될 수 있습니다. 모의 전화는 앱 실행 중에만 동작합니다.
