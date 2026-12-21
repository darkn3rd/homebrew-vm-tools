class VagrantRegistryBrowser < Formula
  desc "Terminal UI for browsing the public Vagrant box registry"
  homepage "https://github.com/darkn3rd/vagrant-registry-browser"
  url "https://github.com/darkn3rd/vagrant-registry-browser/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "a260d1b041afa02761f2e18f5095855b31bc31b9543963c87a40a4fca9149d3e"
  # scripts/bump follows this project's release tags (v1.2.3); --HEAD builds this branch
  head "https://github.com/darkn3rd/vagrant-registry-browser.git", branch: "main"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/vagrant-registry-browser-0.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "98f6162d78f3b1520dd0c4bb4c445678b64bb53b9656e4fa04292a1513e4d988"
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
