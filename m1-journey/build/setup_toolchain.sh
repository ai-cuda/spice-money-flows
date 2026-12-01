set -e
cd /opt/sdk
curl -sL -o flutter.tar.xz https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.1-stable.tar.xz
tar xf flutter.tar.xz && rm flutter.tar.xz
git config --global --add safe.directory /opt/sdk/flutter
curl -sL -o clt.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
mkdir -p android/cmdline-tools && unzip -q clt.zip -d android/cmdline-tools && mv android/cmdline-tools/cmdline-tools android/cmdline-tools/latest && rm clt.zip
export ANDROID_HOME=/opt/sdk/android PATH=/opt/sdk/flutter/bin:/opt/sdk/android/cmdline-tools/latest/bin:$PATH
yes | sdkmanager --licenses >/dev/null
sdkmanager "platform-tools" "platforms;android-35" "platforms;android-36" "build-tools;35.0.0" >/dev/null
flutter config --no-analytics --android-sdk /opt/sdk/android
flutter --version
echo TOOLCHAIN_DONE
