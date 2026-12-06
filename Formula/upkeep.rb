# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream upkeep release (after a hold window) by
# .github/workflows/update-upkeep-formula.yml via scripts/render-upkeep-formula.sh.
# Do not edit Formula/upkeep.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-upkeep-formula.sh instead.
class Upkeep < Formula
  desc "JS/TS repository maintenance toolkit built with Bun"
  homepage "https://github.com/llbbl/upkeep"
  version "0.6.12"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.12/upkeep_0.6.12_darwin_arm64.tar.gz"
      sha256 "533303478e3596fbf8520326fc7a03aeb132c9d25689ff40d2c6ed0fa782d5d1"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.12/upkeep_0.6.12_darwin_amd64.tar.gz"
      sha256 "76a1c3f04979639c1a86243e65119dcc8d87cc9091ac783cedbcc304acdf0eab"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.12/upkeep_0.6.12_linux_arm64.tar.gz"
      sha256 "04db6f04aa500c22411cc48b318f2dba03c63da4e2e4d4fb603cb827ed1bdd37"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.12/upkeep_0.6.12_linux_amd64.tar.gz"
      sha256 "f24c504e58b25d8c051fbcb4552c52a91463fb81593a76fa0ec84aa007dddc23"
    end
  end

  def install
    bin.install "upkeep"
  end

  test do
    assert_match "upkeep v#{version}", shell_output("#{bin}/upkeep --version")
  end
end
