#!/usr/bin/env bash
set -euo pipefail

readonly FLUTTER_VERSION="3.44.0"
readonly FLUTTER_HOME="${HOME}/flutter-${FLUTTER_VERSION}"
readonly FLUTTER_ARCHIVE="flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
readonly FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${FLUTTER_ARCHIVE}"

if [[ ! -x "${FLUTTER_HOME}/bin/flutter" ]]; then
  rm -rf "${FLUTTER_HOME}"
  mkdir -p "${FLUTTER_HOME}"
  curl --fail --location --silent --show-error "${FLUTTER_URL}" \
    | tar --extract --xz --strip-components=1 --directory "${FLUTTER_HOME}"
fi

export PATH="${FLUTTER_HOME}/bin:${PATH}"

flutter config --enable-web

dart_sdk_version="$(<"${FLUTTER_HOME}/bin/cache/dart-sdk/version")"
engine_revision="$(<"${FLUTTER_HOME}/bin/internal/engine.version")"
cat > "${FLUTTER_HOME}/bin/cache/flutter.version.json" <<EOF
{
  "frameworkVersion": "${FLUTTER_VERSION}",
  "channel": "stable",
  "repositoryUrl": "https://github.com/flutter/flutter.git",
  "frameworkRevision": "${engine_revision}",
  "frameworkCommitDate": "1970-01-01 00:00:00.000Z",
  "engineRevision": "${engine_revision}",
  "engineCommitDate": null,
  "engineContentHash": null,
  "engineBuildDate": null,
  "dartSdkVersion": "${dart_sdk_version}",
  "devToolsVersion": "unknown",
  "flutterVersion": "${FLUTTER_VERSION}"
}
EOF

flutter pub get
flutter build web --release
