# Lunaris Chess Android v0.1

Standalone Android WebView wrapper for a chessboard editor and online Stockfish analysis prototype.

## Build
Open this folder in Android Studio, install Android SDK Platform 35, sync Gradle, then run `:app:assembleDebug`. APK output: `app/build/outputs/apk/debug/app-debug.apk`.

A GitHub Actions workflow at the repository root builds the APK and uploads it as an artifact.

## Current limitations
This version does not capture other apps, show a floating overlay, or automatically recognize pieces from screenshots. The Stockfish request uses an online endpoint and needs internet. Use for training and post-game analysis.
