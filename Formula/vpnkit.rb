class Vpnkit < Formula
  desc "Gives a VM a network without root, using the host's own connections"
  homepage "https://github.com/darkn3rd/vpnkit"
  url "https://github.com/darkn3rd/vpnkit/archive/42340d105737658de198210f3fac377ff56c7256.tar.gz"
  version "0.6.0-78"
  sha256 "acab7d8fffba39588453fd8932ad4c4e4a20850d1b8c429b2dd20a6b2be6d5df"
  license "Apache-2.0"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/vpnkit.git", branch: "master"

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
