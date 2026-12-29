# 키오의 영어 단어장

의학 영어 단어 1,676개를 외우는 Flutter 앱 (iOS / Android).

## 구조

| 위치 | 내용 |
|---|---|
| assets/vocab_final.html | 단어장 화면, 동작, 단어 데이터 |
| assets/fonts/ | Gaegu (OFL, assets/licenses) |
| assets/icon/ | 앱 아이콘 icon.png 를 넣는 곳 |
| lib/ | 화면 띄우기, 기록 저장, 뒤로가기 |

## 처음 실행

    flutter pub get
    flutter run

## 아이콘 교체

지금 아이콘은 임시 데이지입니다. assets/icon/icon.png (1024x1024)를 넣은 뒤:

    dart run flutter_launcher_icons
