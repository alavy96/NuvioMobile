#!/bin/sh
set -euo pipefail

echo "==> [Xcode Cloud] ci_post_clone starting..."
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1

JDK17_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
if [ ! -x "$JDK17_HOME/bin/java" ]; then
  echo "==> Installing openjdk@17 via Homebrew..."
  brew install openjdk@17
fi

export JAVA_HOME="$JDK17_HOME"
export PATH="$JAVA_HOME/bin:/opt/homebrew/bin:$PATH"
java -version

REPO_ROOT="${CI_PRIMARY_REPOSITORY_PATH:-$(cd "$(dirname "$0")/../.." && pwd -P)}"
cd "$REPO_ROOT"

echo "==> Creating stub local.properties for Gradle :androidApp config..."
if [ ! -f local.properties ]; then
  mkdir -p "${TMPDIR:-/tmp}/android-sdk-stub"
  printf 'sdk.dir=%s\n' "${TMPDIR:-/tmp}/android-sdk-stub" > local.properties
fi

echo "==> Preparing iOS dependencies (MPVKit, NuvioEngine, NuvioUsenet)..."
./scripts/prepare-ios-dependencies.sh

echo "==> [Xcode Cloud] ci_post_clone complete."
