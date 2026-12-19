class Containerdock < Formula
  desc "Rootless Docker runtime for Apple silicon using Apple container"
  homepage "https://github.com/TomoriLab/containerdock"
  url "https://codeload.github.com/TomoriLab/containerdock/tar.gz/00861339793f0da8893d61103038fa1bd4863cbc"
  version "0.1.1"
  sha256 "52eb9b40bab7bee336797d7a3dc8480d0b39652aec2f6865dc14480756ff7f4d"
  license "MIT"

  depends_on xcode: ["26.0", :build]
  depends_on arch: :arm64
  depends_on "container"
  depends_on "docker"
  depends_on macos: :tahoe

  env :std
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
      This snapshot requires Apple container service 1.8.0. Start the service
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
    assert_equal "d2b5d099a2e3570e60c9ec46a28fafbe933b8553cbe06d863064cc9e44f2e09f", archive.sha256
  end
end
