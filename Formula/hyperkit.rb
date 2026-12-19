class Hyperkit < Formula
  desc "Lightweight hypervisor built on macOS's Hypervisor framework"
  homepage "https://github.com/darkn3rd/hyperkit"
  url "https://github.com/darkn3rd/hyperkit/archive/refs/tags/v0.20210107-ng.1.tar.gz"
  version "0.20210107-ng.1"
  sha256 "58a1590e8c30419863ef3c955ba62ce47a3c38a4072ff10d946bcf9bf4f531c7"
  license "BSD-2-Clause"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/hyperkit.git", branch: "arm64"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/hyperkit-0.20210107-ng.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "853a36aa1ff18a5b2fb312091e581621dc752cbc7bf6240ce7a76735dd8b0b74"
    sha256 cellar: :any_skip_relocation, tahoe:       "43c3813a9d8b830b8c3adcd086cac91caafea48cb5c2fca5647f9ff5dd24d29f"
  end

  depends_on :macos

  def install
    # The tarball has no git history for the Makefile's git describe
    system "make", "GIT_VERSION=v#{version}"
    bin.install "build/hyperkit"
    man1.install "hyperkit.1"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/hyperkit -v 2>&1")
  end
end
