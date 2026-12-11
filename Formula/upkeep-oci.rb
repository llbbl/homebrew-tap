# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream upkeep-oci release (after a hold window) by
# .github/workflows/update-upkeep-oci-formula.yml via scripts/render-upkeep-oci-formula.sh.
# Do not edit Formula/upkeep-oci.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-upkeep-oci-formula.sh instead.
class UpkeepOci < Formula
  desc "Maintenance CLI for Dockerfiles and Compose files"
  homepage "https://github.com/llbbl/upkeep-oci"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep-oci/releases/download/v0.1.0/upkeep-oci_0.1.0_darwin_arm64.tar.gz"
      sha256 "a2a92467e81dd8aa83cca811b812819403b8288f886e5b6ea5c7aed778dff4c4"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-oci/releases/download/v0.1.0/upkeep-oci_0.1.0_darwin_amd64.tar.gz"
      sha256 "a06114229f4a7cdf51a3b0bac7de6f9033eebfd0f68d3f835b008f702a9c10d5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep-oci/releases/download/v0.1.0/upkeep-oci_0.1.0_linux_arm64.tar.gz"
      sha256 "f1cbd00c825afa0ed8439d7caec632286826db9543defc8f57d642c32f0eac4f"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-oci/releases/download/v0.1.0/upkeep-oci_0.1.0_linux_amd64.tar.gz"
      sha256 "23c0f6f17ae21ae7e7e407b72a5cb3219bc6599d4496c49408e78e92ff435857"
    end
  end

  def install
    bin.install "upkeep-oci"
  end

  test do
    assert_equal "#{version}\n", shell_output("#{bin}/upkeep-oci version")
  end
end
