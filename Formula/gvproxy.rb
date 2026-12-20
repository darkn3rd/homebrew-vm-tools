class Gvproxy < Formula
  desc "Network stack for VMs, with port forwarding and DNS, from gvisor-tap-vsock"
  homepage "https://github.com/containers/gvisor-tap-vsock"
  url "https://github.com/containers/gvisor-tap-vsock/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "ba0e775c4126c2a3bb00b1fd3c79eb85bb46ff11c2b39e5c6abafa08272bc6a7"
  license "Apache-2.0"
  # scripts/bump follows upstream's release tags (v1.2.3); --HEAD builds this branch
  head "https://github.com/containers/gvisor-tap-vsock.git", branch: "main"

  bottle do
    root_url "https://github.com/darkn3rd/homebrew-vm-tools/releases/download/gvproxy-0.9.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "673469b7bc994048a4a755b52947f4cf8ad2b587f002338d4926af34c923cdb6"
  end

  depends_on "go" => :build
  depends_on :macos

  def install
    ldflags = "-s -w -X github.com/containers/gvisor-tap-vsock/pkg/types.gitVersion=v#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"gvproxy"), "./cmd/gvproxy"
  end

  test do
    assert_match "gvproxy version v#{version}", shell_output("#{bin}/gvproxy -version")
  end
end
