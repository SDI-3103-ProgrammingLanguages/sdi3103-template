#!/usr/bin/env bash
# Runs once, right after the container is built. Everything that is not a
# devcontainer feature gets installed here.
#
# Keep this script idempotent: Codespaces can re-run it after a rebuild.

set -euo pipefail

echo "==> post-create: installing apt packages"

# DEBIAN_FRONTEND must be set on each sudo invocation. Exporting it in this
# script does nothing, because sudo's env_reset policy wipes it.
APT="sudo env DEBIAN_FRONTEND=noninteractive apt-get"

$APT update -y

# python3 on Ubuntu 24.04 is 3.12.3, which is what verify_setup.sh check 1
#   wants -- installing it here avoids a 4-6 minute CPython source build.
# openjdk-21-jdk is 21.0.11, satisfying check 9. It replaces the java
#   devcontainer feature, which hard-failed the entire container build when
#   SDKMAN returned an empty version list (see devcontainer.json).
# build-essential supplies gcc for the C material.
# sqlite3 supplies the SQL material.
$APT install -y --no-install-recommends \
  python3 \
  python3-pip \
  python3-venv \
  python3-dev \
  openjdk-21-jdk \
  build-essential \
  sqlite3 \
  unzip

# ---------------------------------------------------------------------------
# ELIXIR
#
# Ubuntu 24.04's archive ships Elixir 1.14.0 (Sept 2022), which is too old for
# the Module 7 material, so we install a current Elixir instead.
#
# How: Ubuntu's Erlang (erlang-nox, OTP 25) from apt, plus the OFFICIAL
# precompiled Elixir build for OTP 25 from the elixir-lang GitHub release.
# Nothing is compiled and no third-party apt repo is involved -- deliberately.
# The obvious alternative, the Erlang Solutions repo at
# binaries2.erlang-solutions.com, was serving an EXPIRED TLS CERTIFICATE as of
# 2026-08-22 (re-verified with curl), which under `set -e` would abort this
# whole script and brick the Codespace build.
#
# Elixir 1.18.x is the newest line that still supports OTP 25, so it pairs with
# Ubuntu's Erlang with no Erlang build. It includes the set-theoretic type
# system and type inference. Going to 1.19+/1.20+ would require OTP 27+, which
# Ubuntu does not package -- that would mean building Erlang from source
# (10-20 min) or taking on a third-party repo. Not worth it.
#
# TO BUMP: change the three variables below, and update check 11's version gate
# in verify_setup.sh to match. Checksums are at
# https://github.com/elixir-lang/elixir/releases
# ---------------------------------------------------------------------------
ELIXIR_VERSION="1.18.4"
ELIXIR_OTP="25"
ELIXIR_SHA256="04ecc784c59692ce15511fbba54638d947f0566f5baf69c6542d4bf2ea89cd1a"

$APT install -y --no-install-recommends erlang-nox

echo "==> post-create: installing Elixir ${ELIXIR_VERSION} (OTP ${ELIXIR_OTP})"
elixir_zip="$(mktemp -d)/elixir.zip"
curl -fsSL --retry 3 --retry-delay 5 -o "$elixir_zip" \
  "https://github.com/elixir-lang/elixir/releases/download/v${ELIXIR_VERSION}/elixir-otp-${ELIXIR_OTP}.zip"
echo "${ELIXIR_SHA256}  ${elixir_zip}" | sha256sum -c -
sudo rm -rf /usr/local/lib/elixir
sudo unzip -q -o "$elixir_zip" -d /usr/local/lib/elixir
sudo ln -sf /usr/local/lib/elixir/bin/elixir \
            /usr/local/lib/elixir/bin/elixirc \
            /usr/local/lib/elixir/bin/iex \
            /usr/local/lib/elixir/bin/mix \
            /usr/local/bin/
rm -rf "$(dirname "$elixir_zip")"

sudo apt-get clean
sudo rm -rf /var/lib/apt/lists/*

echo "==> post-create: installing Python packages"
# Installed with sudo on purpose: the console scripts (pytest, mypy, ruff) land
# in /usr/local/bin, which is on PATH for every terminal. --break-system-
# packages is required because Ubuntu marks its python3 externally-managed
# (PEP 668); this is a disposable container, so that is the right trade.
sudo python3 -m pip install --break-system-packages --no-cache-dir --upgrade \
  hypothesis \
  pytest \
  mypy \
  ruff

echo "==> post-create: installing TypeScript"
# Keep stderr: --silent would swallow the reason for a failure, and this is the
# step most likely to hit a transient network blip. One retry, then give up.
npm_ts() { npm install -g --no-fund --no-audit --loglevel error typescript ts-node; }
npm_ts || { echo "==> npm install failed, retrying once in 5s" >&2; sleep 5; npm_ts; }

echo "==> post-create: making scripts executable"
chmod +x verify_setup.sh hello/run_all.sh 2>/dev/null || true

echo ""
echo "==> post-create complete. Run 'bash verify_setup.sh' to check your setup."
