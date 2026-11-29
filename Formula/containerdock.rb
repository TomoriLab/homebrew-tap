class Containerdock < Formula
  desc "Rootless Docker runtime for Apple silicon using Apple container"
  homepage "https://github.com/TomoriLab/containerdock"
  url "https://codeload.github.com/TomoriLab/containerdock/tar.gz/c04cfe951d85f6bf1bd0b9eb1699d76b009e3d4b"
  version "0.1.0-20261129-1795922652"
  sha256 "414b54fd02fcfdaf4121dcbd5beb34d0072e5c5559155921fdaad1b18d109381"
  license "MIT"

  depends_on xcode: ["26.0", :build]
  depends_on arch: :arm64
  depends_on "container"
  depends_on "docker"
  depends_on macos: :tahoe

  allow_network_access! :build

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release", "--force-resolved-versions", "--product", "containerdock"
    build_dir = Pathname(Utils.safe_popen_read("swift", "build", "--disable-sandbox", "-c", "release", "--show-bin-path").strip)
    libexec.install build_dir/"containerdock", *build_dir.glob("*.bundle")
    bin.install_symlink libexec/"containerdock"
    bin.install_symlink libexec/"containerdock" => "nerdctl"
  end

  def caveats
    <<~EOS
      This snapshot requires Apple container service 1.7.1. Start the service
      and initialize your default profile before the first Docker workload:

        container system start
        containerdock doctor
        containerdock init
        containerdock start
    EOS
  end

  test do
    assert_match "containerdock start", shell_output("#{bin}/containerdock --help")
    assert_predicate bin/"nerdctl", :executable?
    archive = libexec/"containerdock_ContainerDockCLI.bundle/Contents/Resources/containerdock-guest-arm64.oci.tar"
    assert_equal "6a7ab7ea2e63986e3e40c87f88d782956b5ac3fe2536ed01e725f263e8076cf7", archive.sha256
  end
end
