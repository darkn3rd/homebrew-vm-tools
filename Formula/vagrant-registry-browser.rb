class VagrantRegistryBrowser < Formula
  desc "Terminal UI for browsing the public Vagrant box registry"
  homepage "https://github.com/darkn3rd/vagrant-registry-browser"

  # Only --HEAD compiles
  head do
    url "https://github.com/darkn3rd/vagrant-registry-browser.git", branch: "main"
    depends_on "rust" => :build
  end

  # The project's own release binaries: installing needs no compiler
  on_macos do
    on_arm do
      url "https://github.com/darkn3rd/vagrant-registry-browser/releases/download/v0.2.1/vrb-aarch64-apple-darwin.tar.xz"
      sha256 "d55ecbee90943a14799c19e4ef0ad21c6f5a27d29bcd6fc73d0179161bcc2f9a"
    end
    on_intel do
      url "https://github.com/darkn3rd/vagrant-registry-browser/releases/download/v0.2.1/vrb-x86_64-apple-darwin.tar.xz"
      sha256 "a099521a890f640dcb98243f498cdbb45dfd11a5cba415178b9fe4acc08e59ea"
    end
  end

  # No arm64 binary for Linux: only --HEAD there
  on_linux do
    on_intel do
      url "https://github.com/darkn3rd/vagrant-registry-browser/releases/download/v0.2.1/vrb-x86_64-unknown-linux-musl.tar.xz"
      sha256 "19e6b2f031adedb27360b7c696071d97cba12ade6e89c592922b8e92001a91e1"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "vrb"
    end
  end

  test do
    assert_match "vrb #{version} (Vagrant Registry Browser)", shell_output("#{bin}/vrb --version")
    assert_match "Usage: vrb", shell_output("#{bin}/vrb --help")
  end
end
