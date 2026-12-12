#!/usr/bin/env bash
#
# Render Formula/cargo-upkeep.rb for a release tag and four archive sha256
# checksums. Emits the formula to stdout.
#
# Usage:
#   render-cargo-upkeep-formula.sh TAG DARWIN_ARM64 DARWIN_AMD64 LINUX_ARM64 LINUX_AMD64
#
# Archive names contain the Rust target but no version; the release tag selects
# the download directory.
#
# Called by .github/workflows/update-cargo-upkeep-formula.yml. Kept as a standalone
# script so the formula template can be regenerated and diffed locally.
set -euo pipefail

if [ "$#" -ne 5 ]; then
  echo "usage: $0 TAG DARWIN_ARM64 DARWIN_AMD64 LINUX_ARM64 LINUX_AMD64" >&2
  exit 2
fi

tag="$1"
da_arm="$2"
da_amd="$3"
lx_arm="$4"
lx_amd="$5"

if [[ ! "$tag" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  echo "invalid release tag: $tag" >&2
  exit 1
fi

for s in "$da_arm" "$da_amd" "$lx_arm" "$lx_amd"; do
  if [[ ! "$s" =~ ^[0-9a-f]{64}$ ]]; then
    echo "invalid sha256: $s" >&2
    exit 1
  fi
done

version="${tag#v}"

# Unquoted heredoc: ${...} bash vars expand; Ruby's #{...} has no '$' so it
# passes through literally.
cat <<EOF
# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream cargo-upkeep release (after a hold window) by
# .github/workflows/update-cargo-upkeep-formula.yml via scripts/render-cargo-upkeep-formula.sh.
# Do not edit Formula/cargo-upkeep.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-cargo-upkeep-formula.sh instead.
class CargoUpkeep < Formula
  desc "Rust project maintenance checks in one cargo subcommand"
  homepage "https://github.com/llbbl/upkeep-rs"
  version "${version}"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep-rs/releases/download/${tag}/cargo-upkeep-aarch64-apple-darwin.tar.gz"
      sha256 "${da_arm}"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-rs/releases/download/${tag}/cargo-upkeep-x86_64-apple-darwin.tar.gz"
      sha256 "${da_amd}"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep-rs/releases/download/${tag}/cargo-upkeep-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "${lx_arm}"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-rs/releases/download/${tag}/cargo-upkeep-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "${lx_amd}"
    end
  end

  def install
    bin.install "cargo-upkeep"
  end

  test do
    assert_equal "cargo-upkeep #{version}\n", shell_output("#{bin}/cargo-upkeep --version")
  end
end
EOF
