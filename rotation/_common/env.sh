#!/usr/bin/env bash
# Shared Python environment setup for OSCAR rotation scripts (uv-managed).
#
# Resolution order for the interpreter:
#   1. PY (explicit override)
#   2. Active uv/venv: VIRTUAL_ENV or UV_PROJECT_ENVIRONMENT
#   3. Repo-local .venv at ${REPO_ROOT}/.venv
#   4. python3 on PATH
#
# Override with PY=/path/to/python3 or VENV_DIR=/path/to/.venv if needed.

_oscar_common_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -z "${REPO_ROOT:-}" ]]; then
    REPO_ROOT="$(cd -- "${_oscar_common_dir}/../.." && pwd)"
fi

if [[ -z "${VENV_DIR:-}" ]]; then
    if [[ -n "${VIRTUAL_ENV:-}" && -x "${VIRTUAL_ENV}/bin/python3" ]]; then
        VENV_DIR="${VIRTUAL_ENV}"
    elif [[ -n "${UV_PROJECT_ENVIRONMENT:-}" && -x "${UV_PROJECT_ENVIRONMENT}/bin/python3" ]]; then
        VENV_DIR="${UV_PROJECT_ENVIRONMENT}"
    elif [[ -x "${REPO_ROOT}/.venv/bin/python3" ]]; then
        VENV_DIR="${REPO_ROOT}/.venv"
    fi
fi

if [[ -z "${PY:-}" ]]; then
    if [[ -n "${VENV_DIR:-}" && -x "${VENV_DIR}/bin/python3" ]]; then
        PY="${VENV_DIR}/bin/python3"
    elif command -v python3 >/dev/null 2>&1; then
        PY="$(command -v python3)"
    fi
fi

if [[ -z "${PY:-}" ]]; then
    echo "[oscar-env] no python3 found; create the uv venv first:" >&2
    echo "  cd ${REPO_ROOT} && uv venv --python 3.12 && uv pip install -e sglang-research/python" >&2
    echo "  or set PY=/path/to/python3" >&2
    exit 1
fi

if [[ -n "${VENV_DIR:-}" ]]; then
    export PATH="${VENV_DIR}/bin:${PATH}"
    export VIRTUAL_ENV="${VENV_DIR}"
fi
