# typed: false
# frozen_string_literal: true

# AUTO-GENERATED on each upstream dotfiles-manager release (after a hold window)
# by .github/workflows/update-dfm-formula.yml via scripts/render-dfm-formula.sh.
# Do not edit Formula/dfm.rb by hand — changes are overwritten on the next
# release. To change formatting, edit scripts/render-dfm-formula.sh instead.
class Dfm < Formula
  desc "Manage, version, and AI-improve dotfiles with a private backup repo"
  homepage "https://github.com/llbbl/dotfiles-manager"
  version "1.14.11"
  license "FSL-1.1-MIT"

  on_macos do
    on_arm do
      url "https://github.com/llbbl/dotfiles-manager/releases/download/v1.14.11/dfm_1.14.11_darwin_arm64.tar.gz"
      sha256 "378ae3bbbb36238b7330d8e99bf2405d72d89314038b171a3f8b1ad694e9fc8d"
    end
    on_intel do
      url "https://github.com/llbbl/dotfiles-manager/releases/download/v1.14.11/dfm_1.14.11_darwin_amd64.tar.gz"
      sha256 "4fdaf4c374a4cc0062c980ceb1a14a98491cd43e1b5cc6d884c73c29c09929e6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/llbbl/dotfiles-manager/releases/download/v1.14.11/dfm_1.14.11_linux_arm64.tar.gz"
      sha256 "4f19e575e9f7e624a2d0dd2aa64761c98e5ab51dce657a45b063fda953f019d9"
    end
    on_intel do
      url "https://github.com/llbbl/dotfiles-manager/releases/download/v1.14.11/dfm_1.14.11_linux_amd64.tar.gz"
      sha256 "5390c59d7fdb505c23d0f98894772622b617f388dcbf2235283f7810918e3cd1"
    end
  end

  def install
    bin.install "dfm"
  end

  test do
    assert_match "dfm #{version}", shell_output("#{bin}/dfm version")
  end
end
