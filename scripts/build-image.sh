#!/usr/bin/env sh

SCRIPT_PATH=$(realpath "$0")
SCRIPTS_DIR_PATH=$(dirname "${SCRIPT_PATH}")
ROOT_PATH=$(dirname "${SCRIPTS_DIR_PATH}")
SRC_PATH="${ROOT_PATH}/src"

actionlint_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t actionlint)"
go_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t golang)"
hadolint_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t hadolint)"
npm_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t npm)"
pre_commit_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t pre-commit)"
terraform_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t terraform)"
tflint_version="$(sh "${SCRIPTS_DIR_PATH}/get-tool-version.sh" -t tflint)"

if command -v podman >/dev/null 2>&1; then
  cmd="podman"
else
  cmd="docker"
fi

case "$(uname -m)" in
  arm64|aarch64)
    platform="linux/arm64/v8"
    ;;
  *)
    platform="linux/amd64"
    ;;
esac

${cmd} build \
  --dns 1.1.1.1 \
  --tag "pre-commit-container:$(date +%s)" \
  --tag "pre-commit-container:latest" \
  --build-arg "ACTIONLINT_VERSION=${actionlint_version}" \
  --build-arg "GO_VERSION=${go_version}" \
  --build-arg "HADOLINT_VERSION=${hadolint_version}" \
  --build-arg "NPM_VERSION=${npm_version}" \
  --build-arg "TERRAFORM_VERSION=${terraform_version}" \
  --build-arg "TFLINT_VERSION=${tflint_version}" \
  --platform "${platform}" \
  --file "${SRC_PATH}/Dockerfile" \
  .
