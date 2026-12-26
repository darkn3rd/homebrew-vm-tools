class VagrantRegistryBrowser < Formula
  desc "Terminal UI for browsing the public Vagrant box registry"
  homepage "https://github.com/darkn3rd/vagrant-registry-browser"
  url "https://github.com/darkn3rd/vagrant-registry-browser/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "718ac7c7ecbe8cbdd939c25bb4539b5facf4d846fce367d157009b8a01e67a94"
  # scripts/bump follows this project's release tags (v1.2.3); --HEAD builds this branch
  head "https://github.com/darkn3rd/vagrant-registry-browser.git", branch: "main"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "vrb #{version} (Vagrant Registry Browser)", shell_output("#{bin}/vrb --version")
    assert_match "Usage: vrb", shell_output("#{bin}/vrb --help")
  end
end
