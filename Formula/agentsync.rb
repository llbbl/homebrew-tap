# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream agentsync release (after a hold window) by
# .github/workflows/update-agentsync-formula.yml via scripts/render-agentsync-formula.sh.
# Do not edit Formula/agentsync.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-agentsync-formula.sh instead.
class Agentsync < Formula
  desc "Provision Claude Code agents into projects as symlinks from one canonical repo"
  homepage "https://github.com/agentic-tooling/agentsync"
  version "0.7.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/agentic-tooling/agentsync/releases/download/v0.7.0/agentsync-v0.7.0-darwin-arm64.tar.gz"
      sha256 "4d66404567e9b7a763571dc0f5ccb4d2483c6b581e2f107084431e614f3dbf52"
    end
    on_intel do
      url "https://github.com/agentic-tooling/agentsync/releases/download/v0.7.0/agentsync-v0.7.0-darwin-amd64.tar.gz"
      sha256 "1ba13c60cceb028d7740f75459de3266486c7e8e6c5f05e8724a6cac762835a2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/agentic-tooling/agentsync/releases/download/v0.7.0/agentsync-v0.7.0-linux-arm64.tar.gz"
      sha256 "87080db42dde023b858c765f3adbac5355d18c589f4f9b4903247a948987a0d3"
    end
    on_intel do
      url "https://github.com/agentic-tooling/agentsync/releases/download/v0.7.0/agentsync-v0.7.0-linux-amd64.tar.gz"
      sha256 "0ac30c2c459c6cd7846402d0faf6a47285ea8cbc06a2160272233220d4181de5"
    end
  end

  def install
    bin.install "agentsync"
  end

  test do
    assert_match "agentsync v#{version}", shell_output("#{bin}/agentsync --version")
  end
end
