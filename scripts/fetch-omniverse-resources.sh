#!/usr/bin/env bash
# Fetch official NVIDIA Omniverse repositories into ./upstream/ and run GPU preflight checks.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
UPSTREAM_DIR="${REPO_ROOT}/upstream"

INCLUDE_WEB_VIEWER=false
INCLUDE_EXAMPLES=false
SKIP_GPU_CHECK=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Clone or update official NVIDIA Omniverse resources into ${UPSTREAM_DIR} (git-ignored).

Options:
  --web-viewer      Also clone NVIDIA-Omniverse/web-viewer-sample (branch 1.5.2, legacy reference)
  --examples        Also clone USD-Tutorials-And-Examples, OpenUSD-Code-Samples, and deep-dive-into-microservices
  --all             Fetch kit-app-template plus all optional repositories above
  --skip-gpu-check  Skip local nvidia-smi RTX/driver preflight check
  -h, --help        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --web-viewer)
      INCLUDE_WEB_VIEWER=true
      shift
      ;;
    --examples)
      INCLUDE_EXAMPLES=true
      shift
      ;;
    --all)
      INCLUDE_WEB_VIEWER=true
      INCLUDE_EXAMPLES=true
      shift
      ;;
    --skip-gpu-check)
      SKIP_GPU_CHECK=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

check_gpu() {
  echo "==> Running GPU & driver preflight check..."
  if ! command -v nvidia-smi >/dev/null 2>&1; then
    echo "WARN: nvidia-smi not found. RTX GPU + NVIDIA driver (>= 550.54.15) required to run USD Explorer / USD Composer."
    return 0
  fi

  local gpu_info
  gpu_info="$(nvidia-smi --query-gpu=name,driver_version,mig.mode.current --format=csv,noheader 2>/dev/null || true)"
  if [[ -z "${gpu_info}" ]]; then
    echo "WARN: Unable to query GPUs via nvidia-smi."
    return 0
  fi

  echo "Detected GPU(s):"
  echo "${gpu_info}" | sed 's/^/  - /'

  if echo "${gpu_info}" | grep -qiE '\b(A100|A800|A30|H100|H200|H800)\b'; then
    echo "WARN: Compute-only GPU (A100/H100/H200) detected. RTX Renderer apps (USD Explorer / USD Composer) are NOT supported here; only headless Kit Service (kit_service) can run."
  fi

  if echo "${gpu_info}" | grep -qi 'Enabled'; then
    echo "WARN: MIG mode appears enabled. NVIDIA drivers disable graphics/Vulkan rendering APIs when MIG partitioning is active."
  fi
}

sync_repo() {
  local name="$1"
  local url="$2"
  local branch="${3:-}"
  local target="${UPSTREAM_DIR}/${name}"

  if [[ -d "${target}/.git" ]]; then
    echo "==> Updating ${name}..."
    git -C "${target}" fetch --tags --prune
    git -C "${target}" pull --ff-only || echo "WARN: Could not fast-forward ${name}; inspect ${target} manually."
  else
    echo "==> Cloning ${name}..."
    if [[ -n "${branch}" ]]; then
      git clone --branch "${branch}" --depth 1 "${url}" "${target}"
    else
      git clone --depth 1 "${url}" "${target}"
    fi
  fi
}

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required but not installed." >&2
  exit 1
fi

if [[ "${SKIP_GPU_CHECK}" == "false" ]]; then
  check_gpu
fi

mkdir -p "${UPSTREAM_DIR}"

sync_repo "kit-app-template" "https://github.com/NVIDIA-Omniverse/kit-app-template.git"

if [[ "${INCLUDE_WEB_VIEWER}" == "true" ]]; then
  sync_repo "web-viewer-sample" "https://github.com/NVIDIA-Omniverse/web-viewer-sample.git" "1.5.2"
fi

if [[ "${INCLUDE_EXAMPLES}" == "true" ]]; then
  sync_repo "USD-Tutorials-And-Examples" "https://github.com/NVIDIA-Omniverse/USD-Tutorials-And-Examples.git"
  sync_repo "OpenUSD-Code-Samples" "https://github.com/NVIDIA-Omniverse/OpenUSD-Code-Samples.git"
  sync_repo "deep-dive-into-microservices" "https://github.com/NVIDIA-Omniverse/deep-dive-into-microservices.git"
fi

cat <<EOF

Done! Upstream Omniverse resources are available under:
  ${UPSTREAM_DIR}

Included templates in upstream/kit-app-template/templates/apps/:
  - usd_explorer     (USD Explorer + omni_usd_explorer_setup)
  - usd_composer     (USD Composer + omni_usd_composer_setup)
  - usd_viewer       (USD Viewer + streaming messaging)
  - kit_base_editor  (Minimal OpenUSD editor)
  - kit_service      (Headless non-RTX microservice)

Next steps:
  1. cd "${UPSTREAM_DIR}/kit-app-template"
  2. ./repo.sh template new        # Choose USD Explorer or USD Composer (+ streaming layer if needed)
  3. ./repo.sh build
  4. ./repo.sh launch              # Or: ./repo.sh launch -- --no-window
  5. ./repo.sh package_container --image-tag omniverse-usd-explorer:latest
EOF
