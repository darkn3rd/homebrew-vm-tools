class VagrantRogue < Formula
  desc "Vagrant for current Ruby versions, from the rogue fork"
  homepage "https://github.com/darkn3rd/rogue"
  url "https://github.com/darkn3rd/rogue/archive/refs/tags/v2.4.9-ng2.1.tar.gz"
  version "2.4.9-ng2.1"
  sha256 "237b2742bc74dcc44785838702832a260852645d4eb6faf9332b42c8763c5e77"
  license all_of: [
    "BUSL-1.1",
    "Apache-2.0", # openssl
    "MIT", # libyaml
    any_of: ["Ruby", "BSD-2-Clause"],
  ]
  revision 1
  # scripts/bump follows this fork's release tags (v1.2.3-ng4.1); --HEAD builds this branch
  head "https://github.com/darkn3rd/rogue.git", branch: "ng-2"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/vagrant-rogue-2.4.9-ng2.1_1"
    sha256 arm64_tahoe: "f8cc0b7aed413b62f93064c3b32c024815aa54133315dc531fb295176d6e74cf"
    sha256 tahoe:       "444c33e823fb9a70636a5750d83e88c2ceba44a34f6059a799c6cf514504bad9"
  end

  depends_on "ca-certificates"

  uses_from_macos "perl" => :build
  uses_from_macos "libarchive" # for bsdtar, which unpacks boxes
  uses_from_macos "libffi"
  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Vagrant runs on its own Ruby, as HashiCorp's packages do: rogue supports Ruby 3.3 to 4.0, and
  # Homebrew has no Intel bottles of ruby and openssl. scripts/bump doesn't update these three, so
  # a security fix in one of them needs a new url, sha256 and revision here.
  resource "ruby" do
    url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.10.tar.gz"
    sha256 "b53eef3371fa5d3e3b74340edcd015f06d5d8853968d4e539a5264fce41ed9f1"
  end

  resource "openssl" do
    url "https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz"
    sha256 "809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03"
  end

  resource "libyaml" do
    url "https://github.com/yaml/libyaml/releases/download/0.2.7/yaml-0.2.7.tar.gz"
    sha256 "0c39256b8be0fc689f5c7bfdea1bc9f3fb1fd648468fd3cc6fd375e09ffb6f13"
  end

  def install
    embedded = libexec/"embedded"
    deps = buildpath/"deps"

    # Static, so that Ruby needs neither of them once it is built
    resource("openssl").stage do
      system "./Configure", "no-shared", "no-tests", "no-module", "--prefix=#{deps}", "--libdir=lib",
                            "--openssldir=#{embedded}/ssl"
      system "make"
      system "make", "install_sw"
    end
    resource("libyaml").stage do
      system "./configure", "--disable-shared", "--with-pic", "--prefix=#{deps}"
      system "make", "install"
    end
    certificates = formula_opt_prefix("ca-certificates")/"share/ca-certificates/cacert.pem"
    (embedded/"ssl").install_symlink certificates => "cert.pem"

    resource("ruby").stage do
      system "./configure", "--prefix=#{embedded}", "--disable-install-doc", "--disable-yjit",
                            "--disable-zjit", "--without-gmp", "--with-openssl-dir=#{deps}",
                            "--with-libyaml-dir=#{deps}"
      system "make"
      system "make", "install"
    end

    ENV["GEM_HOME"] = libexec
    system embedded/"bin/gem", "build", "vagrant.gemspec", "--output=vagrant.gem"
    system embedded/"bin/gem", "install", "--no-document", "vagrant.gem"
    # Logs of building the native gems, which name Homebrew's build tools
    rm Dir[libexec/"**/{mkmf.log,gem_make.out}"]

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

    ruby = libexec/"embedded/bin/ruby"
    openssl_version = resource("openssl").version
    assert_match "OpenSSL #{openssl_version} ",
                 shell_output("#{ruby} -ropenssl -e 'puts OpenSSL::OPENSSL_LIBRARY_VERSION'")
    assert_path_exists shell_output("#{ruby} -ropenssl -e 'print OpenSSL::X509::DEFAULT_CERT_FILE'")
    system ruby, "-rpsych", "-rfiddle", "-rzlib", "-e", ""
  end
end
