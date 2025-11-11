#!/bin/bash

# Flutter environment setup script

export JAVA_HOME=$HOME/jdk-21.0.1
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$HOME/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

echo "Flutter environment configured!"
echo "JAVA_HOME: $JAVA_HOME"
echo "ANDROID_HOME: $ANDROID_HOME"
echo ""
echo "Available commands:"
echo "  flutter doctor    - Check Flutter installation"
echo "  flutter run       - Run the app"
echo "  flutter build apk - Build APK for Android"
echo ""
echo "To use these settings in your current shell, run:"
echo "  source setup_env.sh"
