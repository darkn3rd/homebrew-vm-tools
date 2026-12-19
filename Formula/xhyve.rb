class Xhyve < Formula
  desc "Lightweight hypervisor, with HyperKit's VPNKit network device"
  homepage "https://github.com/darkn3rd/xhyve"
  url "https://github.com/darkn3rd/xhyve/archive/d9d055383a61b9079d4c7084e09cbfcf6a187e9a.tar.gz"
  version "0.2.0-168"
  sha256 "d953423cd22ff7a29f8fda6f07b74ee2db4356e23e6285b7323d989a70754940"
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
