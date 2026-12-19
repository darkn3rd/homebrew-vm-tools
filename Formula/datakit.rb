class Datakit < Formula
  desc "Git-backed database that a VM can mount over 9P"
  homepage "https://github.com/darkn3rd/datakit"
  url "https://github.com/darkn3rd/datakit/archive/e047e55a2dfa3aaec02398d7d7699f4f7afd2b47.tar.gz"
  version "1.0.0"
  sha256 "ffbde4a81a4542f2fd489f65325870c93aae079f918e9cfbf0a56bed2832976b"
  license "Apache-2.0"
  # scripts/bump follows this fork's release tags (v1.2.3-ng.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/datakit.git", branch: "master"

  depends_on "opam" => :build
  depends_on "pkgconf" => :build
  # DataKit needs OCaml older than 4.08, which has no Apple silicon support
  depends_on arch: :x86_64
  depends_on :macos

  uses_from_macos "m4" => :build

  def install
    ENV["OPAMROOT"] = buildpath/".opam"
    ENV["OPAMYES"] = "1"
    ENV["OPAMCOLOR"] = "never"
    # opam must not install system packages itself
    ENV["OPAMNODEPEXTS"] = "1"
    # choosing versions this old can take opam's solver longer than its default limit
    ENV["OPAMSOLVERTIMEOUT"] = "1200"

    system "opam", "init", "--bare", "--no-setup", "--disable-sandboxing"
    # OCaml before 4.08 is only in opam's archive repository
    system "opam", "switch", "create", "./", "ocaml-base-compiler.4.07.1", "--no-install",
           "--repos=default,archive=git+https://github.com/ocaml/opam-repository-archive"
    # base 0.14 needs OCaml 4.08, but opam would still pick it
    system "opam", "pin", "add", "--switch=./", "base", "v0.13.2", "--no-action"
    # the archive's package for this release has version limits the source's own files lack
    system "opam", "install", "--switch=./", "datakit.1.0.0", "--deps-only"
    system "opam", "exec", "--switch=./", "--", "dune", "build", "--profile=release", "-p", "datakit"
    # dune's install folder only has a link into the build tree
    bin.install (buildpath/"_build/install/default/bin/datakit").realpath => "datakit"
  end

  test do
    assert_match "datakit", shell_output("#{bin}/datakit --help=plain")
  end
end
