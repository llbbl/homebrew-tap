#!/usr/bin/env bash
#
# Render Formula/upkeep-oci.rb for a given upkeep-oci release tag and its four archive
# sha256 checksums. Emits the formula to stdout.
#
# Usage:
#   render-upkeep-oci-formula.sh TAG DARWIN_ARM64 DARWIN_AMD64 LINUX_ARM64 LINUX_AMD64
#
# Example:
#   render-upkeep-oci-formula.sh v0.1.0 a2a924... a06114... f1cbd0... 23c0f6... > Formula/upkeep-oci.rb
#
# upkeep-oci ships GoReleaser-style archives named
#   upkeep-oci_<version>_<os>_<arch>.tar.gz   (version has no leading 'v', underscores)
# i.e. the same scheme as upkeep, so this mirrors scripts/render-upkeep-formula.sh.
#
# Called by .github/workflows/update-upkeep-oci-formula.yml. Kept as a standalone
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

# AUTO-GENERATED on each upstream upkeep-oci release (after a hold window) by
# .github/workflows/update-upkeep-oci-formula.yml via scripts/render-upkeep-oci-formula.sh.
# Do not edit Formula/upkeep-oci.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-upkeep-oci-formula.sh instead.
class UpkeepOci < Formula
  desc "Maintenance CLI for Dockerfiles and Compose files"
  homepage "https://github.com/llbbl/upkeep-oci"
  version "${version}"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep-oci/releases/download/${tag}/upkeep-oci_${version}_darwin_arm64.tar.gz"
      sha256 "${da_arm}"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-oci/releases/download/${tag}/upkeep-oci_${version}_darwin_amd64.tar.gz"
      sha256 "${da_amd}"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep-oci/releases/download/${tag}/upkeep-oci_${version}_linux_arm64.tar.gz"
      sha256 "${lx_arm}"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-oci/releases/download/${tag}/upkeep-oci_${version}_linux_amd64.tar.gz"
      sha256 "${lx_amd}"
    end
  end

  def install
    bin.install "upkeep-oci"
  end

  test do
    assert_equal "#{version}\n", shell_output("#{bin}/upkeep-oci version")
  end
end
EOF
