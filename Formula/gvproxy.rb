class Gvproxy < Formula
  desc "Network stack for VMs, with port forwarding and DNS, from gvisor-tap-vsock"
  homepage "https://github.com/containers/gvisor-tap-vsock"
  # Upstream's own release binary, for Apple silicon and Intel: installing needs no compiler
  url "https://github.com/containers/gvisor-tap-vsock/releases/download/v0.9.1/gvproxy-darwin"
  sha256 "25d14c07b1aa04a99ceca014be7fb723be045a8884320b59e5b14dbe58e1eff3"
  license "Apache-2.0"

  # Only --HEAD compiles
  head do
    url "https://github.com/containers/gvisor-tap-vsock.git", branch: "main"
    depends_on "go" => :build
  end

  depends_on :macos

  def install
    if build.head?
      ldflags = "-s -w -X github.com/containers/gvisor-tap-vsock/pkg/types.gitVersion=v#{version}"
      system "go", "build", *std_go_args(ldflags:, output: bin/"gvproxy"), "./cmd/gvproxy"
    else
      bin.install "gvproxy-darwin" => "gvproxy"
    end
  end

  test do
    assert_match "gvproxy version v#{version}", shell_output("#{bin}/gvproxy -version")
  end
end
