class VagrantRogue < Formula
  desc "Vagrant for current Ruby versions, from the rogue fork"
  homepage "https://github.com/darkn3rd/rogue"
  url "https://github.com/darkn3rd/rogue/archive/refs/tags/v2.4.9-ng2.1.tar.gz"
  version "2.4.9-ng2.1"
  sha256 "237b2742bc74dcc44785838702832a260852645d4eb6faf9332b42c8763c5e77"
  license "BUSL-1.1"
  # scripts/bump follows this fork's release tags (v1.2.3-ng4.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/rogue.git", branch: "ng-2"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/vagrant-rogue-2.4.9-ng2.1"
    rebuild 1
    sha256 cellar: :any, arm64_tahoe: "71deab69b652fbb167b73dc80962d6e19fd899cb40f87560d7fe8042982cf6af"
  end

  depends_on "openssl@4" # the one Homebrew's Ruby uses, as both load into one process
  # rogue supports Ruby 3.3 to 4.0: once Homebrew's ruby is 4.1, this becomes ruby@4.0
  depends_on "ruby"

  uses_from_macos "libarchive" # for bsdtar, which unpacks boxes

  def install
    ENV["GEM_HOME"] = libexec
    system "gem", "build", "vagrant.gemspec", "--output=vagrant.gem"
    system "gem", "install", "--no-document", "vagrant.gem"
    # Updates come from Homebrew: Vagrant's own check offers HashiCorp's 2.4.9 as newer
    (bin/"vagrant").write_env_script libexec/"bin/vagrant",
                                     GEM_HOME: libexec, VAGRANT_CHECKPOINT_DISABLE: "1"
  end

  def caveats
    <<~EOS
      HashiCorp's vagrant cask installs a vagrant command too. To see which one runs:
        which vagrant
    EOS
  end

  test do
    ENV["VAGRANT_HOME"] = testpath/"home"
    # the tag's 2.4.9-ng2 is 2.4.9.ng2 as a gem version
    gem_version = version.to_s.tr("-", ".")
    assert_match "Vagrant #{gem_version}", shell_output("#{bin}/vagrant --version")
    system bin/"vagrant", "init", "--minimal", "example/box"
    assert_match 'config.vm.box = "example/box"', (testpath/"Vagrantfile").read
    assert_match "No plugins installed", shell_output("#{bin}/vagrant plugin list")
  end
end
