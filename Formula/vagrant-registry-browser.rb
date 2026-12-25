class VagrantRegistryBrowser < Formula
  desc "Terminal UI for browsing the public Vagrant box registry"
  homepage "https://github.com/darkn3rd/vagrant-registry-browser"
  url "https://github.com/darkn3rd/vagrant-registry-browser/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "bf93f6576125803b4a4d58ae4cc12f140050bf355f0b34f7dd03e800ed80d38e"
  # scripts/bump follows this project's release tags (v1.2.3); --HEAD builds this branch
  head "https://github.com/darkn3rd/vagrant-registry-browser.git", branch: "main"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/vagrant-registry-browser-0.2.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "77eae05d4521cb2498c88bcd729380c26d9c7cb3f90c94901440d37c309b4696"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "vrb #{version} (Vagrant Registry Browser)", shell_output("#{bin}/vrb --version")
    assert_match "Usage: vrb", shell_output("#{bin}/vrb --help")
  end
end
