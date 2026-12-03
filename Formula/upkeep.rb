# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream upkeep release (after a hold window) by
# .github/workflows/update-upkeep-formula.yml via scripts/render-upkeep-formula.sh.
# Do not edit Formula/upkeep.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-upkeep-formula.sh instead.
class Upkeep < Formula
  desc "JS/TS repository maintenance toolkit built with Bun"
  homepage "https://github.com/llbbl/upkeep"
  version "0.6.11"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.11/upkeep_0.6.11_darwin_arm64.tar.gz"
      sha256 "7dcc6c7ab2cea608a2e410ddca83b1ae1c4976d2e6c2bc5f7dab8a1e68816512"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.11/upkeep_0.6.11_darwin_amd64.tar.gz"
      sha256 "6aa25b857829a0ba488eef16ab3ae04e85496fa4651787fd6df7bc32244364f2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.11/upkeep_0.6.11_linux_arm64.tar.gz"
      sha256 "0cabb324efe0d014f7943c444517fbd6a97351cf8dcd85a9e935a897a16bd38c"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep/releases/download/v0.6.11/upkeep_0.6.11_linux_amd64.tar.gz"
      sha256 "43b52c28c8de3b6a5f14e5c600a51a86b69e155c98f129cae5f56f5793904f4a"
    end
  end

  def install
    bin.install "upkeep"
  end

  test do
    assert_match "upkeep v#{version}", shell_output("#{bin}/upkeep --version")
  end
end
