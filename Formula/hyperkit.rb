class Hyperkit < Formula
  desc "Lightweight hypervisor built on macOS's Hypervisor framework"
  homepage "https://github.com/darkn3rd/hyperkit"
  url "https://github.com/darkn3rd/hyperkit/archive/5fb5003ad3bc74872fdf5de6e7276c612b879b42.tar.gz"
  version "0.20210107-20"
  sha256 "c26ba5947e7f2b61c3bba711257503c6336c1e65c851b1c69c43e26607985314"
  license "BSD-2-Clause"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/hyperkit.git", branch: "arm64"

  depends_on :macos

  def install
    # The tarball has no git history for the Makefile's git describe
    sha = stable.url[%r{/archive/(\h{40})\.tar\.gz}, 1] if build.stable?
    system "make", "GIT_VERSION=v#{version}", "GIT_VERSION_SHA1=#{sha}"
    bin.install "build/hyperkit"
    man1.install "hyperkit.1"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/hyperkit -v 2>&1")
  end
end
