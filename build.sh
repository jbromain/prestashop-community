#!/usr/bin/env bash
#
# Builds the community (open source) release of PrestaShop from the official
# sources, and optionally publishes it as a release of this repository.
#
# Usage: ./build.sh <tag> [--publish] [--src-dir <dir>] [--output-dir <dir>] [--repo <owner/name>]
#
# Requirements: git, php (8.1+ for PrestaShop 9) with the zip extension,
# composer, node + npm (Node 20 for PrestaShop 9, Node 16 for PrestaShop 8),
# make, zip, and gh (only with --publish).

set -euo pipefail

PRESTASHOP_REPOSITORY="${PRESTASHOP_REPOSITORY:-https://github.com/PrestaShop/PrestaShop.git}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TAG=""
PUBLISH=false
SRC_DIR="${SCRIPT_DIR}/.build/PrestaShop"
OUTPUT_ROOT="${SCRIPT_DIR}/releases"
RELEASE_REPO="${RELEASE_REPO:-jbromain/prestashop-community}"

usage() {
    sed -n '3,10p' "$0" | sed 's/^# \{0,1\}//'
}

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

while [ $# -gt 0 ]; do
    case "$1" in
        --publish) PUBLISH=true ;;
        --src-dir) SRC_DIR="${2:?--src-dir needs a value}"; shift ;;
        --output-dir) OUTPUT_ROOT="${2:?--output-dir needs a value}"; shift ;;
        --repo) RELEASE_REPO="${2:?--repo needs a value}"; shift ;;
        -h|--help) usage; exit 0 ;;
        -*) usage >&2; fail "unknown option $1" ;;
        *) [ -z "$TAG" ] || fail "only one tag can be built at a time"; TAG="$1" ;;
    esac
    shift
done

[ -n "$TAG" ] || { usage >&2; fail "missing the PrestaShop tag to build (e.g. 9.2.1)"; }

required_commands=(git php composer node npm make zip)
if [ "$PUBLISH" = true ]; then
    required_commands+=(gh)
fi
for command in "${required_commands[@]}"; do
    command -v "$command" >/dev/null 2>&1 || fail "'$command' is required but was not found in PATH"
done
php -r 'exit(class_exists("ZipArchive") ? 0 : 1);' || fail "the PHP zip extension is required"

# Fail before a build of several minutes rather than after it.
if [ "$PUBLISH" = true ] && gh release view "$TAG" --repo "$RELEASE_REPO" >/dev/null 2>&1; then
    fail "release ${TAG} already exists on ${RELEASE_REPO}"
fi

# 1. Clone the PrestaShop repository on first run, update it afterwards.
if [ -d "${SRC_DIR}/.git" ]; then
    echo "--- Updating ${SRC_DIR}"
    git -C "$SRC_DIR" fetch --tags --force --prune origin
else
    echo "--- Cloning ${PRESTASHOP_REPOSITORY} into ${SRC_DIR}"
    mkdir -p "$(dirname "$SRC_DIR")"
    # Blobless clone: full tag history, file contents fetched on checkout only.
    git clone --filter=blob:none --no-checkout "$PRESTASHOP_REPOSITORY" "$SRC_DIR"
fi

# 2. Check out the requested version.
git -C "$SRC_DIR" rev-parse --verify --quiet "refs/tags/${TAG}^{commit}" >/dev/null \
    || fail "tag '${TAG}' does not exist in ${PRESTASHOP_REPOSITORY}"
git -C "$SRC_DIR" checkout --force --quiet "refs/tags/${TAG}"
COMMIT="$(git -C "$SRC_DIR" rev-parse HEAD)"
echo "--- Checked out ${TAG} (${COMMIT})"

# The release tool only reads committed files (git archive), but warn about
# toolchain versions that are known to break the asset build.
MAJOR="${TAG%%.*}"
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
if [ "$MAJOR" -ge 9 ] && [ "$NODE_MAJOR" != 20 ]; then
    echo "WARNING: PrestaShop ${MAJOR} is built with Node 20, found Node ${NODE_MAJOR}" >&2
elif [ "$MAJOR" -eq 8 ] && [ "$NODE_MAJOR" != 16 ]; then
    echo "WARNING: PrestaShop 8 is built with Node 16, found Node ${NODE_MAJOR}" >&2
fi

# 3. Build the release with the official tool. No --version: the release keeps
# the version declared in the sources, as the official builds do.
OUTPUT_DIR="${OUTPUT_ROOT}/${TAG}"
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"

build_options=(--destination-dir="$OUTPUT_DIR")
# --distribution (app/metadata.json) only exists since PrestaShop 9.2.
if grep -q "'distribution'" "${SRC_DIR}/tools/build/CreateRelease.php"; then
    build_options+=(--distribution=open_source)
fi

echo "--- Building ${TAG}, this takes several minutes"
(cd "$SRC_DIR" && php tools/build/CreateRelease.php "${build_options[@]}")

shopt -s nullglob
zip_files=("$OUTPUT_DIR"/prestashop_*.zip)
xml_files=("$OUTPUT_DIR"/prestashop_*.xml)
shopt -u nullglob
[ ${#zip_files[@]} -eq 1 ] && [ ${#xml_files[@]} -eq 1 ] \
    || fail "expected one prestashop_*.zip and one prestashop_*.xml in ${OUTPUT_DIR}"

# CreateRelease.php does not check the exit code of the zip command: make sure
# the archive really contains the shop before going further.
# shellcheck disable=SC2016 # PHP code, the variables are not shell variables
php -r '$zip = new ZipArchive(); exit($zip->open($argv[1]) === true && $zip->locateName("prestashop.zip") !== false ? 0 : 1);' "${zip_files[0]}" \
    || fail "${zip_files[0]} does not contain prestashop.zip, the build is incomplete"

echo "--- Release built:"
ls -lh "${zip_files[0]}" "${xml_files[0]}"

# 4. Optionally attach the build to a new release of this repository.
if [ "$PUBLISH" = false ]; then
    exit 0
fi

# Same wording as the releases published by hand: "(stable)", "(beta 1)", "(RC 1)".
release_options=()
case "$TAG" in
    *-beta.*) label="beta ${TAG##*-beta.}" ;;
    *-rc.*) label="RC ${TAG##*-rc.}" ;;
    *-*) label="${TAG#*-}" ;;
    *) label="stable" ;;
esac

if [ "$label" != stable ]; then
    release_options+=(--prerelease)
else
    # Latest is set explicitly: a patch release of an older branch (e.g. 9.1.6
    # published after 9.2.1) must not take that flag.
    highest_stable="$(
        {
            gh release list --repo "$RELEASE_REPO" --limit 1000 --exclude-drafts --exclude-pre-releases \
                --json tagName --jq '.[].tagName'
            echo "$TAG"
        } | grep -v -e '-' | sort -V | tail -n 1
    )"
    if [ "$highest_stable" = "$TAG" ]; then
        release_options+=(--latest)
    else
        release_options+=(--latest=false)
    fi
fi

notes="Version ${TAG%%-*} (${label}).
Last commit: ${COMMIT}

To install PrestaShop, you should download prestashop_*.zip file.

To upgrade from a previous version, place the prestashop_*.zip and prestashop_*.xml files in your-admin-directory/autoupgrade/download"

echo "--- Publishing release ${TAG} on ${RELEASE_REPO}"
gh release create "$TAG" "${zip_files[0]}" "${xml_files[0]}" \
    --repo "$RELEASE_REPO" \
    --title "Prestashop ${TAG}" \
    --notes "$notes" \
    "${release_options[@]}"
