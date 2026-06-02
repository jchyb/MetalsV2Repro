#!/usr/bin/env bash
# Publishes minim:pub1 and minim:pub2 to the local Maven repository (~/.m2).
#
# Handles the circular dependency: MODULE.bazel lists these artifacts as maven
# deps, but Bazel can't resolve @maven until the artifacts exist locally.
# This script temporarily removes them, publishes, then restores everything.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
MAVEN_REPO="file://${HOME}/.m2/repository"
OUTPUT_BASE="$(bazel info output_base 2>/dev/null)"

echo "Publishing minim artifacts to ${HOME}/.m2..."

# --- 1. Temporarily remove minim artifacts from MODULE.bazel ---
cp "${REPO_ROOT}/MODULE.bazel" "${REPO_ROOT}/MODULE.bazel.bak"
restore() { mv "${REPO_ROOT}/MODULE.bazel.bak" "${REPO_ROOT}/MODULE.bazel"; }
trap restore ERR

sed -i '' '/"minim:pub[12]:0.0.1"/d' "${REPO_ROOT}/MODULE.bazel"

# --- 2. Publish ---
MAVEN_REPO="${MAVEN_REPO}" bazel run //:p1
MAVEN_REPO="${MAVEN_REPO}" bazel run //:p2

# --- 3. Restore MODULE.bazel ---
restore
trap - ERR

# --- 4. Re-pin ---
bazel run @maven//:pin

# --- 5. Add minim to the file:// repository mapping ---
# Coursier finds these via its own cache and omits the repository URL from the
# lock file, so rules_jvm_external can't create the download repo without it.
python3 - <<'EOF'
import json

path = "maven_install.json"
with open(path) as f:
    data = json.load(f)

file_repo = next((k for k in data["repositories"] if k.startswith("file:/")), None)
if file_repo:
    repos = data["repositories"][file_repo]
    for artifact in ["minim:pub1", "minim:pub2"]:
        if artifact not in repos:
            repos.insert(0, artifact)
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print(f"Fixed repository mapping in {path}")
EOF

# --- 6. Evict stale maven external repo so it regenerates from updated lock ---
rm -rf "${OUTPUT_BASE}/external/rules_jvm_external~~maven~maven"

echo "Done. Run: bazel build //..."
