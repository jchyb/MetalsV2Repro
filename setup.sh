#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
M2="${HOME}/.m2/repository"

echo "Installing minim artifacts to ${M2}..."
for artifact in minim/pub1/0.0.1 minim/pub2/0.0.1; do
    mkdir -p "${M2}/${artifact}"
    cp "${REPO_ROOT}/local-maven-repo/${artifact}/"* "${M2}/${artifact}/"
done

echo "Done. Run: bazel build //..."
