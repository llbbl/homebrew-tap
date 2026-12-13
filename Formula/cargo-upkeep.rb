# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream cargo-upkeep release (after a hold window) by
# .github/workflows/update-cargo-upkeep-formula.yml via scripts/render-cargo-upkeep-formula.sh.
# Do not edit Formula/cargo-upkeep.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-cargo-upkeep-formula.sh instead.
class CargoUpkeep < Formula
  desc "Rust project maintenance checks in one cargo subcommand"
  homepage "https://github.com/llbbl/upkeep-rs"
  version "0.4.6"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.6/cargo-upkeep-aarch64-apple-darwin.tar.gz"
      sha256 "aeaaec326363574c046b43ca6c1e99f58d9dfe2083ae43ff3172c2dbb4bb50cc"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.6/cargo-upkeep-x86_64-apple-darwin.tar.gz"
      sha256 "26e4a543590cc83dea22765faf8abe4bdca0d5ead864ae325b881be7609649b7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.6/cargo-upkeep-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "60a9de279bb35e0cf885b9cee2477a5c9bef1447a350e8e455cf6f22444b9782"
    end
    on_intel do
      url "https://github.com/llbbl/upkeep-rs/releases/download/v0.4.6/cargo-upkeep-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3562f75e3090d755acdbc30014553e8720a5ed2a227cdf4b9592a9f2ac8529c9"
    end
  end

  def install
    bin.install "cargo-upkeep"
  end

  test do
    assert_equal "cargo-upkeep #{version}\n", shell_output("#{bin}/cargo-upkeep --version")
  end
end
