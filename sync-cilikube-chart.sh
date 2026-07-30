#!/usr/bin/env bash
# Mirror cilikube Helm chart → this repo, package, and refresh index.yaml.
# Usage:
#   CILIKUBE_SRC=/path/to/cilikube ./sync-cilikube-chart.sh
#   ./sync-cilikube-chart.sh /path/to/cilikube
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="${1:-${CILIKUBE_SRC:-}}"
if [[ -z "${SRC}" ]]; then
  for candidate in "${ROOT}/../cilikube" "/root/cilikube" "${HOME}/cilikube"; do
    if [[ -d "${candidate}/deployments/helm/cilikube" ]]; then
      SRC="${candidate}"
      break
    fi
  done
fi

CHART_SRC="${SRC}/deployments/helm/cilikube"
DEST="${ROOT}/ciliverse/cilikube"
OUT="${ROOT}/ciliverse/charts"
URL="${CHARTS_URL:-https://charts.cillian.website}"

if [[ ! -d "${CHART_SRC}" ]]; then
  echo "error: chart source not found: ${CHART_SRC}" >&2
  echo "hint: pass path to cilikube clone or set CILIKUBE_SRC" >&2
  exit 1
fi

echo "==> sync ${CHART_SRC} → ${DEST}"
mkdir -p "${DEST}"
rsync -a --delete --exclude '.helmignore' "${CHART_SRC}/" "${DEST}/"
if [[ ! -f "${DEST}/.helmignore" ]]; then
  cat >"${DEST}/.helmignore" <<'EOF'
.DS_Store
.git
*.md
.gitignore
EOF
fi

VERSION="$(awk '/^version:/ {print $2; exit}' "${DEST}/Chart.yaml")"
echo "==> package cilikube-${VERSION}"
mkdir -p "${OUT}"
helm package "${DEST}" -d "${OUT}"

echo "==> helm repo index (${URL})"
if [[ -f "${OUT}/index.yaml" ]]; then
  helm repo index "${OUT}" --url "${URL}" --merge "${OUT}/index.yaml"
else
  helm repo index "${OUT}" --url "${URL}"
fi

echo "==> done"
echo "    chart:  ${OUT}/cilikube-${VERSION}.tgz"
echo "    index:  ${OUT}/index.yaml"
echo "    page:   ${OUT}/index.html  (edit banner/list if version changed)"
echo "    next:   commit + deploy ciliverse/charts/ to charts.cillian.website"
