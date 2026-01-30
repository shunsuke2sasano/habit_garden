# Habit Garden Setup

## Code Generation (Isar)
1) flutter pub get
2) flutter pub run build_runner build --delete-conflicting-outputs

## iOS Setup
1) cd ios
2) pod repo update
3) pod install
4) cd ..
5) flutter clean
6) flutter pub get
7) flutter pub run build_runner build --delete-conflicting-outputs
8) flutter run -d ios

If the `pod` command is missing, install CocoaPods first.
