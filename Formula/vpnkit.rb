class Vpnkit < Formula
  desc "Gives a VM a network without root, using the host's own connections"
  homepage "https://github.com/darkn3rd/vpnkit"
  url "https://github.com/darkn3rd/vpnkit/archive/refs/tags/v0.6.0-ng.2.tar.gz"
  version "0.6.0-ng.2"
  sha256 "d175a246d32ec5b2136dfd903fa1df88ce42d62da8bdb403ceb37632bda44e70"
  license "Apache-2.0"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/vpnkit.git", branch: "master"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/vpnkit-0.6.0-ng.2"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "42f39efdb68764e3f8fa85e7b205a75d6680f67801537b00de1afb88866e90a4"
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
    # The lock files fetch menhir from INRIA's GitLab, which can answer with a "busy" page in place
    # of the archive. opam's cache has the same file, under the checksum the lock files pin.
    menhir_sha512 = "aafad186f328ae8dd4cc69af0f30c1a0b208cf5148a7a94c150099be03838503" \
                    "c5ec12918de26cd7f794b5a72f114bc1bae8d81058bd0ea10372a3b06818687e"
    inreplace Dir["dune.lock/menhir*.pkg"],
              "https://gitlab.inria.fr/fpottier/menhir/-/archive/20260209/archive.tar.gz",
              "https://opam.ocaml.org/cache/sha512/aa/#{menhir_sha512}"
    system "dune", "build", "--workspace=dune-workspace.ci", "--profile=release", "@install"
    # dune's install folder only has a link into the build tree
    bin.install (buildpath/"_build/install/default/bin/vpnkit").realpath => "vpnkit"
  end

  test do
    assert_match "vpnkit", shell_output("#{bin}/vpnkit --help=plain")
  end
end
