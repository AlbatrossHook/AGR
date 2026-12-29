#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFAULT_REPO_URL="https://github.com/AlbatrossHook/AGR"
DEFAULT_ABI="arm64-v8a"
DEFAULT_PKG="qing.agr.runtime"
DEFAULT_CHANNEL="milestone"

APK_PATH=""
VERSION=""
VERSION_CODE=""
ABI="${DEFAULT_ABI}"
PKG_NAME="${DEFAULT_PKG}"
CHANNEL="${DEFAULT_CHANNEL}"
REPO_URL="${DEFAULT_REPO_URL}"
PUB_DATE="$(date +%Y-%m-%d)"
DRY_RUN=0
CHECK_ONLY=0

usage() {
  cat <<'EOF'
Usage:
  Stage & update metadata:
    bash scripts/publish_apk.sh --apk <path> --version <X.Y.Z[-mN]> --version-code <N> [options]

  Verify repository hygiene & metadata:
    bash scripts/publish_apk.sh --check-only

Options:
  --apk <path>            Path to compiled Release APK (never copied into Git history)
  --version <ver>         Version string without leading 'v', e.g. 0.11.0-m20 or 1.0.0
  --version-code <int>    Expected Android versionCode (verified against SemVer formula)
  --abi <abi>             Target ABI (default: arm64-v8a)
  --pkg <package>         Expected Android package name (default: qing.agr.runtime)
  --channel <name>        Release channel: milestone | stable (default: milestone)
  --repo-url <url>        Public GitHub repo URL (default: https://github.com/AlbatrossHook/AGR)
  --date <YYYY-MM-DD>     Release date (default: today)
  --dry-run               Validate & preview changes without writing files
  --check-only            Audit git-tracked files, JSON, checksums, links, and privacy hygiene
  -h, --help              Show this help and exit
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --apk) APK_PATH="${2:-}"; shift 2 ;;
    --version) VERSION="${2:-}"; shift 2 ;;
    --version-code) VERSION_CODE="${2:-}"; shift 2 ;;
    --abi) ABI="${2:-}"; shift 2 ;;
    --pkg) PKG_NAME="${2:-}"; shift 2 ;;
    --channel) CHANNEL="${2:-}"; shift 2 ;;
    --repo-url) REPO_URL="${2:-}"; shift 2 ;;
    --date) PUB_DATE="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --check-only) CHECK_ONLY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "ERROR: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

run_checks() {
  python3 - "${ROOT_DIR}" <<'PY'
import json
import os
import re
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
errors = []

# 1. Check git-tracked files for forbidden binary/secret extensions
res = subprocess.run(["git", "-C", str(root), "ls-files"], capture_output=True, text=True)
if res.returncode != 0:
    errors.append(f"git ls-files failed: {res.stderr.strip()}")
    tracked = []
else:
    tracked = [line.strip() for line in res.stdout.splitlines() if line.strip()]

bad_exts = (".apk", ".aab", ".jks", ".keystore", ".img", ".erofs", ".properties", ".pem", ".key")
for rel in tracked:
    low = rel.lower()
    if low.endswith(bad_exts) or rel.startswith(("staging/", "dist/", "build/")):
        errors.append(f"forbidden tracked file: {rel}")

# 2. If repo has no commits yet, also check working-tree files outside gitignored paths
scan_paths = tracked[:]
if not scan_paths:
    for p in sorted(root.rglob("*")):
        if not p.is_file():
            continue
        rel = p.relative_to(root).as_posix()
        if rel.startswith((".git/", "staging/", "dist/", "build/")):
            continue
        scan_paths.append(rel)

# 3. Privacy & internal-info leak scan on text files (skip this script itself for banlist literals)
banned_literals = [
    "gitee.com",
    "WanQingGit",
    "agr.git",
    "wan6qing",
    "pureblueai",
    "android-gsi-runtime",
    "/home/",
    "AGENTS.md",
    "docs/pitfalls/",
    "scripts/wt.sh",
    "scripts/git_safe_commit.sh",
    "GVISOR_PATCHED.txt",
    "eab501ca",
    "wsrsdq6p8ht8ukjn",
    "5de29060",
    "fad08334",
]
text_exts = (".md", ".txt", ".json", ".svg", ".sh", ".yml", ".yaml")
for rel in scan_paths:
    if rel == "scripts/publish_apk.sh":
        continue
    if not rel.endswith(text_exts):
        continue
    p = root / rel
    if not p.is_file():
        continue
    content = p.read_text(encoding="utf-8", errors="replace")
    for bad in banned_literals:
        if bad in content:
            errors.append(f"privacy/internal leak '{bad}' in {rel}")

# 4. Validate releases/latest.json
latest_path = root / "releases" / "latest.json"
if not latest_path.is_file():
    errors.append("missing releases/latest.json")
else:
    try:
        latest = json.loads(latest_path.read_text(encoding="utf-8"))
        for k in ("product", "full_name", "channel", "tag", "version_name", "version_code",
                  "package_name", "published_at", "release_page_url", "assets", "notes_file", "checksums_file"):
            if k not in latest:
                errors.append(f"latest.json missing key: {k}")
        if not isinstance(latest.get("assets"), list) or not latest["assets"]:
            errors.append("latest.json assets must be a non-empty list")
        else:
            for i, a in enumerate(latest["assets"]):
                for ak in ("name", "abi", "size_bytes", "sha256", "download_url"):
                    if ak not in a:
                        errors.append(f"latest.json assets[{i}] missing key: {ak}")
                if not re.fullmatch(r"[0-9a-f]{64}", str(a.get("sha256", ""))):
                    errors.append(f"latest.json assets[{i}] invalid sha256")
                if not isinstance(a.get("size_bytes"), int) or a["size_bytes"] <= 0:
                    errors.append(f"latest.json assets[{i}] invalid size_bytes")
        for ref_key in ("notes_file", "checksums_file"):
            ref = latest.get(ref_key)
            if ref and not (root / ref).is_file():
                errors.append(f"latest.json {ref_key} target missing: {ref}")
    except Exception as exc:
        errors.append(f"invalid releases/latest.json: {exc}")

# 5. Validate releases/SHA256SUMS.txt
sums_path = root / "releases" / "SHA256SUMS.txt"
if not sums_path.is_file():
    errors.append("missing releases/SHA256SUMS.txt")
else:
    sum_lines = [ln.strip() for ln in sums_path.read_text(encoding="utf-8").splitlines() if ln.strip() and not ln.strip().startswith("#")]
    if not sum_lines:
        errors.append("releases/SHA256SUMS.txt is empty")
    for ln in sum_lines:
        if not re.fullmatch(r"[0-9a-f]{64}  [A-Za-z0-9._-]+", ln):
            errors.append(f"invalid SHA256SUMS line: {ln}")

# 6. Validate local markdown links & image refs in top-level markdown docs
link_re = re.compile(r'(?:!?\[[^\]]*\]\(([^)#]+)(?:#[^)]*)?\)|(?:src|href)="([^"#]+)(?:#[^"]*)?")')
for md_name in ("README.md", "README_EN.md", "CHANGELOG.md", "FAQ.md", "FAQ_EN.md"):
    md_path = root / md_name
    if not md_path.is_file():
        errors.append(f"missing {md_name}")
        continue
    text = md_path.read_text(encoding="utf-8")
    for m in link_re.finditer(text):
        target = (m.group(1) or m.group(2) or "").strip()
        if not target or target.startswith(("http://", "https://", "mailto:", "#")):
            continue
        if not (md_path.parent / target).exists():
            errors.append(f"broken relative link '{target}' in {md_name}")

if errors:
    for e in errors:
        print(f"FAIL: {e}", file=sys.stderr)
    sys.exit(1)

print("PASS: agr-release hygiene, metadata, checksums, and link checks")
PY
}

if [ "${CHECK_ONLY}" -eq 1 ]; then
  run_checks
  exit 0
fi

if [ -z "${APK_PATH}" ] || [ -z "${VERSION}" ] || [ -z "${VERSION_CODE}" ]; then
  echo "ERROR: --apk, --version, and --version-code are required (or use --check-only)" >&2
  usage >&2
  exit 2
fi

if [ ! -f "${APK_PATH}" ] || [ ! -s "${APK_PATH}" ]; then
  echo "ERROR: APK file missing or empty: ${APK_PATH}" >&2
  exit 1
fi

REPO_URL="${REPO_URL%/}"
TAG="v${VERSION#v}"
CLEAN_VERSION="${VERSION#v}"
ASSET_NAME="AGR-${TAG}-${ABI}.apk"
STAGING_DIR="${ROOT_DIR}/staging"
STAGED_APK="${STAGING_DIR}/${ASSET_NAME}"
STAGED_SUM="${STAGING_DIR}/${ASSET_NAME}.sha256"
SUMS_FILE="${ROOT_DIR}/releases/SHA256SUMS.txt"
LATEST_FILE="${ROOT_DIR}/releases/latest.json"
NOTES_FILE="${ROOT_DIR}/releases/${TAG}.md"

# Validate SemVer & versionCode deterministically
python3 - "${CLEAN_VERSION}" "${VERSION_CODE}" "${APK_PATH}" <<'PY'
import re
import sys
import zipfile

ver, vc_raw, apk = sys.argv[1], sys.argv[2], sys.argv[3]
m = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)(?:-m(\d+))?", ver)
if not m:
    raise SystemExit(f"ERROR: invalid version '{ver}' (expected X.Y.Z or X.Y.Z-mN)")
major, minor, patch = int(m.group(1)), int(m.group(2)), int(m.group(3))
pre = int(m.group(4)) if m.group(4) is not None else 99
if major > 2146 or not (0 <= minor <= 99) or not (0 <= patch <= 99) or not (0 <= pre <= 99):
    raise SystemExit(f"ERROR: version '{ver}' out of versionCode encoding bounds")
if m.group(4) is not None and pre >= 99:
    raise SystemExit(f"ERROR: prerelease '-m{pre}' must be in 0..98")
expected_vc = major * 1_000_000 + minor * 10_000 + patch * 100 + pre
if not vc_raw.isdigit() or int(vc_raw) != expected_vc:
    raise SystemExit(f"ERROR: versionCode mismatch: got {vc_raw}, expected {expected_vc} for {ver}")

with zipfile.ZipFile(apk, "r") as zf:
    bad = zf.testzip()
    if bad is not None:
        raise SystemExit(f"ERROR: corrupted APK ZIP entry: {bad}")
    names = set(zf.namelist())
    if "AndroidManifest.xml" not in names or "classes.dex" not in names:
        raise SystemExit("ERROR: APK missing AndroidManifest.xml or classes.dex")
print(f"OK: validated ZIP & versionCode={expected_vc} for {ver}")
PY

# Optional aapt2 / apksigner verification
AAPT2_BIN="$(command -v aapt2 || true)"
APKSIGNER_BIN="$(command -v apksigner || true)"
if [ -n "${AAPT2_BIN}" ]; then
  BADGING="$("${AAPT2_BIN}" dump badging "${APK_PATH}" 2>/dev/null | head -n 5 || true)"
  echo "INFO: aapt2 badging: $(echo "${BADGING}" | head -n 1)"
else
  echo "NOTE: aapt2 not found; skipped manifest dump check"
fi
if [ -n "${APKSIGNER_BIN}" ]; then
  "${APKSIGNER_BIN}" verify "${APK_PATH}" >/dev/null
  echo "OK: apksigner signature verified"
else
  echo "NOTE: apksigner not found; skipped signature verification"
fi

SIZE_BYTES="$(stat -c '%s' "${APK_PATH}")"
SHA256="$(sha256sum "${APK_PATH}" | awk '{print $1}')"
RELEASE_PAGE_URL="${REPO_URL}/releases/tag/${TAG}"
DOWNLOAD_URL="${REPO_URL}/releases/download/${TAG}/${ASSET_NAME}"

echo "PLAN: asset=${ASSET_NAME} size_bytes=${SIZE_BYTES} sha256=${SHA256}"
echo "PLAN: release_page=${RELEASE_PAGE_URL}"
echo "PLAN: download_url=${DOWNLOAD_URL}"

if [ "${DRY_RUN}" -eq 1 ]; then
  echo "DRY-RUN: no files written"
  exit 0
fi

mkdir -p "${STAGING_DIR}" "${ROOT_DIR}/releases"
cp -f "${APK_PATH}" "${STAGED_APK}"
printf '%s  %s\n' "${SHA256}" "${ASSET_NAME}" > "${STAGED_SUM}"

# Idempotently update releases/SHA256SUMS.txt
python3 - "${SUMS_FILE}" "${ASSET_NAME}" "${SHA256}" <<'PY'
import sys
from pathlib import Path

sums_path, asset_name, sha = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
lines = []
if sums_path.is_file():
    for ln in sums_path.read_text(encoding="utf-8").splitlines():
        s = ln.strip()
        if not s:
            continue
        parts = s.split()
        if len(parts) >= 2 and parts[-1] == asset_name:
            continue
        lines.append(s)
lines.append(f"{sha}  {asset_name}")
sums_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY

# Update releases/latest.json
python3 - "${LATEST_FILE}" "${CHANNEL}" "${TAG}" "${CLEAN_VERSION}" "${VERSION_CODE}" \
  "${PKG_NAME}" "${PUB_DATE}" "${RELEASE_PAGE_URL}" "${ASSET_NAME}" "${ABI}" \
  "${SIZE_BYTES}" "${SHA256}" "${DOWNLOAD_URL}" <<'PY'
import json
import sys
from pathlib import Path

(
    out_path, channel, tag, ver, vc_s, pkg, pub_date,
    rel_url, asset_name, abi, size_s, sha, dl_url
) = sys.argv[1:]

payload = {
    "product": "AGR",
    "full_name": "Any Guest Runtime",
    "channel": channel,
    "tag": tag,
    "version_name": ver,
    "version_code": int(vc_s),
    "package_name": pkg,
    "published_at": pub_date,
    "min_android_sdk": 29,
    "min_android_version": "10",
    "target_android_sdk": 35,
    "release_page_url": rel_url,
    "assets": [
        {
            "name": asset_name,
            "abi": abi,
            "size_bytes": int(size_s),
            "sha256": sha,
            "download_url": dl_url,
        }
    ],
    "notes_file": f"releases/{tag}.md",
    "checksums_file": "releases/SHA256SUMS.txt",
}
Path(out_path).write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY

# Create release notes template only if absent
if [ ! -f "${NOTES_FILE}" ]; then
  cat > "${NOTES_FILE}" <<EOF
# AGR ${TAG}

Release date / 发布日期: ${PUB_DATE}

| Field / 项目 | Value / 值 |
| :--- | :--- |
| Asset / 安装包 | \`${ASSET_NAME}\` |
| Package / 包名 | \`${PKG_NAME}\` |
| Version / 版本 | \`${TAG}\` (\`versionCode: ${VERSION_CODE}\`) |
| ABI | \`${ABI}\` |
| Size / 大小 | \`${SIZE_BYTES}\` bytes |
| SHA-256 | \`${SHA256}\` |

## Highlights / 更新要点

- TODO: summarize user-visible changes.
EOF
fi

echo "OK: staged ${STAGED_APK}"
echo "OK: updated ${SUMS_FILE} and ${LATEST_FILE}"
echo "NEXT:"
echo "  1. Review/edit ${NOTES_FILE}"
echo "  2. Run: bash scripts/publish_apk.sh --check-only"
echo "  3. Push tag ${TAG} and upload ${STAGED_APK} + ${STAGED_SUM} to ${REPO_URL}/releases/new"
