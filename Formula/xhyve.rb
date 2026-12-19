class Xhyve < Formula
  desc "Lightweight hypervisor, with HyperKit's VPNKit network device"
  homepage "https://github.com/darkn3rd/xhyve"
  url "https://github.com/darkn3rd/xhyve/archive/refs/tags/v0.2.0-ng.1.tar.gz"
  version "0.2.0-ng.1"
  sha256 "9ee2e9ccdca2231c990cf59550f8803ace963ce486e3ea1b50b5315fb3b46c15"
  license "BSD-2-Clause"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/xhyve.git", branch: "arm64"

  depends_on :macos

  def install
    # The tarball has no git history for the Makefile's git describe
    system "make", "GIT_VERSION=v#{version}"
    bin.install "build/xhyve"
    man1.install "xhyve.1"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/xhyve -v 2>&1")
  end
end
