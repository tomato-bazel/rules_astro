#!/usr/bin/env bash
set -euo pipefail

patch_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cp "$patch_dir/aspect-npm-lifecycle-execroot.patch" "$patch_dir/aspect-npm-module-version.patch" .
git apply "$patch_dir/site-smoke-test-bindir.patch"
cat >> MODULE.bazel <<'MODULE'

git_override(
    module_name = "aspect_rules_js",
    remote = "https://github.com/aspect-build/rules_js.git",
    commit = "6490339438ca7d683bd268811a15376ff45d83c1",
    patches = [
        "//:aspect-npm-module-version.patch",
        "//:aspect-npm-lifecycle-execroot.patch",
    ],
    patch_strip = 1,
)
MODULE
