# 우리진료 프로토타입 수정 및 검수 안내

## 실행 환경

프로젝트 루트의 .fvmrc가 FVM stable을 선택한다. 검수 시 사용한 Flutter는 3.38.5, Dart는 3.10.4다. 이 Mac에서 flutter를 직접 호출하면 다른 SDK가 선택되므로 아래 명령을 사용한다.

```sh
fvm flutter --version
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter build apk --release
```

연결한 기기에서 직접 실행하려면 `fvm flutter run --release`를 사용한다. Android 릴리즈는 현재 로컬 테스트용 디버그 키로 서명한다. 기기 알림 아이콘 이름을 변경할 때는 android/app/src/main/res/raw/clinic_keep.xml도 수정한다.

## 시나리오

1. 홈에서 **바로 진료 신청하기**를 누른다. 과목별 진료보기에서 과목을 누르면 증상 입력부터 시작한다. 감기/독감과 소화불량은 내과, 방광염은 비뇨기과, 안과는 안과로 표시한다. 증상 입력에서 뒤로 가면 홈으로 돌아간다.
2. 과목·의사·약국은 미선택 상태로 시작한다. 선택하면 다음 버튼이 활성화된다. 지역 → 동작구 → 선택으로 8곳 중 5곳만 볼 수 있다. 직접 선택 시 목록에서 행을 누르고 상세 시트에서 선택을 확정한다.
3. 신청 완료에서 **확인**을 누르면 홈으로 돌아오고 3초 뒤 모의 전화가 뜬다. **응답**을 누르면 WAV가 한 번 재생된다. 다른 통화 버튼은 안내만 표시한다.
4. 재생 완료 후 홈으로 돌아온다. 5초 뒤 앱 안의 처방전 카드와 OS 로컬 알림을 함께 요청한다. 처방전 확인에서 약국 선택하기를 누른다. 추천은 중앙내과의원 민소희, 직접 선택은 해당 병원과 의사를 표시한다. 뒤로 가면 처방전, 다시 뒤로 가면 홈 카드가 복구된다.
5. 추천 또는 직접 선택 경로로 처방전을 전송하고 **확인**을 누른다. 홈에서 5초 후 조제 완료 카드와 OS 알림이 뜬다.
6. 알림을 누르고 최종 완료에서 **다시 시작**을 누른다. 이 버튼은 반복 테스트를 위해 원본에 추가했다. 이전 입력과 화면을 쌓지 않고 홈 맨 위로 돌아간다.

## 자주 수정하는 위치

|수정 대상|파일과 기준|
|---|---|
|진료과와 아이콘|[clinic.dart](../lib/models/clinic.dart)의 departments에서 이름과 파일명을 함께 관리한다. categories는 홈의 순서다.|
|신청 진행률과 확인 정보|[consultation_page.dart](../lib/pages/consultation/consultation_page.dart)의 step, ConsultationSummary, SummaryRow를 확인한다.|
|색상·서체·자간|[design.dart](../lib/theme/design.dart)에서 공통 색과 글자 스타일을 수정한다.|
|대기 시간과 반복 실행|[home_page.dart](../lib/pages/home/home_page.dart)의 callDelay, noticeDelay와 openNotice를 확인한다.|
|알림 문구·이미지|[notifications.dart](../lib/services/notifications.dart)의 Notice 두 항목을 수정한다. 시스템 알림은 같은 문구를 한 줄로 전달한다.|
|알림 여백·그림자|[notice_banner.dart](../lib/pages/home/widgets/notice_banner.dart)에서 카드 안쪽을 수정한다. 카드 위치는 홈의 SafeArea 아래 12, 좌우 20이다.|
|음성 교체|assets/audio/consultation.wav를 교체한다. 파일명이 변경되면 [consultation_audio.dart](../lib/services/consultation_audio.dart)의 asset도 변경한다.|
|사진·아이콘|[assets.dart](../lib/widgets/assets.dart)의 vectors에는 실제 SVG만 등록한다. PNG는 기본 파일 및 2.0x와 3.0x 폴더에 같은 이름으로 둔다.|
|공통 화면|[flow.dart](../lib/widgets/flow.dart)에서 버튼, 목록, 시트, 완료 레이아웃을 수정한다.|

## 홈 정렬 수정

[home_cards.dart](../lib/pages/home/widgets/home_cards.dart)의 ConsultationButton은 139×40, 내부 여백은 좌우 12와 상하 8이다. HospitalTab은 높이 32에 좌우 10, 상하 4를 적용한다. 글자 크기가 커져도 CenteredLabel이 여백 안에서 한 줄로 유지한다. 실제 폰트로 탭과 버튼의 중심과 여백을 검사하는 테스트는 [home_alignment_test.dart](../test/home_alignment_test.dart)에 있다.

## Flutter 렌더링 검수

홈은 [전체 길이 미리보기](home@3x.png)에서 확인할 수 있다. 아래는 375×734 논리 픽셀 화면을 축소한 결과다. 실제 시스템 영역과 키보드, OS 알림은 포함하지 않았다.

|신청·선택|상세·진행|확인·완료|
|---|---|---|
|![진료과](screens/departments.png)|![증상](screens/symptom.png)|![의사 선택](screens/choose.png)|
|![지역](screens/region.png)|![동작구](screens/filtered.png)|![처방전](screens/prescription.png)|
|![의사 목록](screens/list.png)|![병원 상세](screens/sheet.png)|![확인](screens/summary.png)|
|![신청](screens/complete.png)|![수신](screens/call.png)|![통화](screens/talking.png)|
|![처방전 알림](screens/notice.png)|![약국 선택](screens/pharmacy.png)|![약국 목록](screens/phlist.png)|
|![약국 상세](screens/phsheet.png)|![전송](screens/sent.png)|![조제 알림](screens/noticeph.png)|
|![완료](screens/final.png)|||

## 검증 범위

- 프로젝트의 FVM stable SDK로 flutter analyze, flutter test, flutter build apk --debug를 실행한다.
- test/scenario_test.dart에서 연속 실행, 중복 탭, 작은 화면, 키보드, 진료과 8개와 알림 복구를 검사한다. test/widget_test.dart에서 헤더 스크롤, 토스트, 추천 및 직접 선택을 검사한다.
- 네이티브 오디오 재생과 기기 알림은 테스트 대역을 사용한다. 사용자가 OS 알림을 허용하지 않아도 앱 안의 카드로 진행할 수 있다. 기기 알림은 OS에 5초 뒤로 예약한다. 앱 내 카드와 모의 전화는 앱 타이머로 동작한다.
- 병원 8곳과 약국 5곳의 사진은 Figma에서 3배수로 내보냈다. 퀴앤코플러스와 바름약국은 전용 상세 사진을 사용하고 나머지는 목록 사진을 확대한다. 이빈후과는 원본 표기를 유지하고 완료 화면은 테스트로 수정했다.

## 수신 진동과 화면 크기 검수

- [CallVibration](../lib/services/call_vibration.dart)에서 모바일 진동을 시작하고 멈춘다. [IncomingCallPage](../lib/pages/call/incoming_call_page.dart)는 수신 화면이 맨 앞에 있고 앱이 활성 상태일 때만 진동을 허용한다. 응답, 화면 종료 또는 앱 비활성화 시 진동을 중지한다.
- Android의 [MainActivity](../android/app/src/main/kotlin/com/changs/prototype/prototype/MainActivity.kt)에서 rhythm 배열을 바꾸면 된다. 기본값은 450ms 진동, 180ms 쉼, 450ms 진동, 1320ms 쉼이다. iOS에서는 2.4초마다 시스템 진동을 요청한다.
- [진동 테스트](../test/call_vibration_test.dart)는 Flutter에서 Android로 보내는 시작·정지 명령을 검증한다. 실제 진동 강도는 기기·설정에 따라 달라진다.
- [화면 검수 테스트](../test/responsive_flow_test.dart)는 320×480부터 1024×1366까지 16가지 해상도와 글자 배율 조합에서 직접 선택 경로를 끝까지 진행한다. 640×320과 812×375 가로 화면도 포함한다. 키보드가 열린 뒤 높이가 260 미만이면 입력창과 하단 버튼이 보이도록 제목과 진행 표시를 일시적으로 숨긴다.

## 앱 이름과 시작 화면

- 이름은 우리진료다. Flutter는 lib/main.dart, Android는 android/app/src/main/res/values/brand.xml, iOS는 ios/Runner/Info.plist에서 변경한다. 웹은 web/index.html과 web/manifest.json을 함께 수정한다.
- [아이콘과 스플래시 원본 코드](../tool/brand.swift)에서 symbol은 십자가와 미소, splash는 워드마크와 배치를 담당한다. macOS 프로젝트 루트에서 `swift tool/brand.swift`를 실행하면 Android, iOS, 웹의 이미지가 다시 생성된다. 수동 교체한 리소스도 덮어쓰므로 수정 전 확인한다.
- Android는 API 26 이상 적응형 아이콘과 API 33 이상 단색 레이어를 지원한다. 네이티브 시작 화면은 홈이 준비되는 시점에 사라진다. 별도 대기 시간은 없다.

|앱 아이콘|시작 화면 중앙 이미지|
|---|---|
|![아이콘](branding/icon.png)|![시작 화면](branding/splash.png)|

## 하단 시트

[LocationSheet](../lib/widgets/flow.dart)의 bottomGap이 시스템 안전 영역 위에 더할 여백이다. 현재 20이며 사진과 버튼 사이에는 16을 둔다. 버튼은 고정하고 윗부분만 스크롤한다. test/responsive_flow_test.dart에서 두 시트 모두 스크롤 전 버튼 위치와 시스템 영역 간격을 검사한다.
