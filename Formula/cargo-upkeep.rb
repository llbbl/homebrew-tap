# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream cargo-upkeep release (after a hold window) by
# .github/workflows/update-cargo-upkeep-formula.yml via scripts/render-cargo-upkeep-formula.sh.
# Do not edit Formula/cargo-upkeep.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-cargo-upkeep-formula.sh instead.
class CargoUpkeep < Formula
  desc "Rust project maintenance checks in one cargo subcommand"
  homepage "https://github.com/llbbl/upkeep-rs"
  version "0.4.11"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.11/cargo-upkeep-aarch64-apple-darwin.tar.gz"
      sha256 "a3068684bff781a2fb766a1ab1ac654402fb3a636268370e24c058457579045e"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.11/cargo-upkeep-x86_64-apple-darwin.tar.gz"
      sha256 "e302e48958d6c5e6d96297c15f7fc8976a1da6e1091b99930f6107d400cbc187"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.11/cargo-upkeep-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e90022c851171332cdc4af10f02cad22eab233bf28922aa75717198ca9482b86"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.11/cargo-upkeep-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "82f0c86bd1c72b725ab24119e28daa933f97b870f5006ff8af00ce9bc3affc12"
    end
  end

  def install
    bin.install "cargo-upkeep"
  end

  test do
    assert_equal "cargo-upkeep #{version}\n", shell_output("#{bin}/cargo-upkeep --version")
  end
end
