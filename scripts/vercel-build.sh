#!/usr/bin/env bash
set -euo pipefail

flutter_version="3.47.7"
flutter_dir="${TMPDIR:-/tmp}/flutter-${flutter_version}"

if [[ ! -x "${flutter_dir}/bin/flutter" ]]; then
  git clone --depth 1 --branch "${flutter_version}" \
    https://github.com/flutter/flutter.git "${flutter_dir}"
fi

"${flutter_dir}/bin/flutter" pub get
"${flutter_dir}/bin/flutter" build web --release
