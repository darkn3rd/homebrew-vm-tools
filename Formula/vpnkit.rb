class Vpnkit < Formula
  desc "Gives a VM a network without root, using the host's own connections"
  homepage "https://github.com/darkn3rd/vpnkit"
  url "https://github.com/darkn3rd/vpnkit/archive/refs/tags/v0.6.0-ng.1.tar.gz"
  version "0.6.0-ng.1"
  sha256 "b099e66fdf05128ed2dae9b283e85d5df1bed5a7374a63c058e2389d59a9476c"
  license "Apache-2.0"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/vpnkit.git", branch: "master"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/vpnkit-0.6.0-ng.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "bc94487d557fad75a420d4348b6f34c1c3f18bee49c5b698cd2bd50f01d2afac"
  end

  depends_on "dune" => :build
  depends_on "pkgconf" => :build
  depends_on :macos

  def install
    # dune.lock pins the compiler and every OCaml package; dune downloads and builds them
    # in the build tree, so nothing comes from or goes to an opam root
    ENV["DUNE_CACHE"] = "disabled"
    # Some packages build with make, which races in parallel (num), and Homebrew's MAKEFLAGS
    # would reach them through dune. dune still builds in parallel.
    ENV.deparallelize
    system "dune", "build", "--workspace=dune-workspace.ci", "--profile=release", "@install"
    # dune's install folder only has a link into the build tree
    bin.install (buildpath/"_build/install/default/bin/vpnkit").realpath => "vpnkit"
  end

  test do
    assert_match "vpnkit", shell_output("#{bin}/vpnkit --help=plain")
  end
end
