cd ios
rm -rf Pods Podfile.lock Runner.xcworkspace
pod deintegrate
pod setup
pod install
cd ..
flutter clean
flutter pub get
flutter run -d 00008140-001205C41EA2801C