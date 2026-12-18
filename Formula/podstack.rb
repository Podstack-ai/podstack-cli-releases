class Podstack < Formula
  desc "CLI for the Podstack GPU cloud and inference platform"
  homepage "https://podstack.ai"
  version "1.5.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.0/podstack_darwin_arm64.tar.gz"
      sha256 "68d914d7cc119838c9cc79848bcb1b5654846dd0213f0c7fb422a63ffe876a1d"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.0/podstack_darwin_amd64.tar.gz"
      sha256 "05970c0d372bbb5e3fef5d39f10100e5ae3df6499be5bdcb7e3bb2c66049a82b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.0/podstack_linux_arm64.tar.gz"
      sha256 "736c3de2ca2730cc5ef8410045cff31a90a3bc1f13a15337e6effa747107f640"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.0/podstack_linux_amd64.tar.gz"
      sha256 "070fff81267d01c44c8d145df0e804a4eed1618c1e4d348bb9912528e1ed40df"
    end
  end

  def install
    bin.install "podstack"
  end

  test do
    assert_match "1.5.0", shell_output("#{bin}/podstack version")
  end
end
