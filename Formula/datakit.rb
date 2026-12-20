class Datakit < Formula
  desc "Git-backed database that a VM can mount over 9P"
  homepage "https://github.com/darkn3rd/datakit"
  url "https://github.com/darkn3rd/datakit/archive/refs/tags/v1.0.0-ng.4.tar.gz"
  version "1.0.0-ng.4"
  sha256 "20d066d8b6a500f7261b61a90d802c350ef08351e7da72d5bda332dacbcb4a0c"
  license "Apache-2.0"
  revision 1
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/datakit.git", branch: "ng"

  depends_on "opam" => :build
  depends_on "pkgconf" => :build
  depends_on :macos

  uses_from_macos "m4" => :build

  def install
    ENV["OPAMROOT"] = buildpath/".opam"
    ENV["OPAMYES"] = "1"
    ENV["OPAMCOLOR"] = "never"
    # opam must not install system packages itself
    ENV["OPAMNODEPEXTS"] = "1"

    # opam-overlay has patched copies of the 2019 packages that don't build on newer OCaml. They
    # keep their version numbers, so listing the overlay first makes opam take them. Many of the
    # 2019 packages are only in opam's archive repository.
    system "opam", "init", "--bare", "--no-setup", "--disable-sandboxing"
    system "opam", "repo", "add", "--dont-select", "archive",
           "git+https://github.com/ocaml/opam-repository-archive"
    system "opam", "repo", "add", "--dont-select", "ng-overlay", buildpath/"opam-overlay"
    system "opam", "switch", "create", "./", "ocaml-base-compiler.4.14.5", "--no-install",
           "--repos=ng-overlay,default,archive"
    # The 2019 core first, at the versions DataKit 1.0.0 was built with: left to choose them along
    # with everything else, opam's solver can run past its time limit. cmdliner 2.0 removed the
    # API that DataKit and these packages' tools use.
    system "opam", "install", "--switch=./", "irmin.1.4.0", "irmin-git.1.3.0", "irmin-mem.1.3.0",
           "git.1.11.5", "decompress.0.7", "named-pipe.0.4.0", "cmdliner<2.0.0"
    system "opam", "install", "--switch=./", "datakit.1.0.0", "--deps-only"
    # datakit --version prints the version dune reads from datakit.opam, which names none
    inreplace "datakit.opam", /\Aopam-version: "2.0"\n/, "\\0version: \"#{version}\"\n"
    # the release profile keeps deprecation alerts from newer fmt and cmdliner from being errors
    system "opam", "exec", "--switch=./", "--", "dune", "build", "--profile=release", "-p", "datakit"
    # dune's install folder only has a link into the build tree
    bin.install (buildpath/"_build/install/default/bin/datakit").realpath => "datakit"
  end

  test do
    assert_match "datakit", shell_output("#{bin}/datakit --help=plain")
    assert_equal version.to_s, shell_output("#{bin}/datakit --version").strip
  end
end
