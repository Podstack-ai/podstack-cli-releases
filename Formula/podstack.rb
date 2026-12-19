class Podstack < Formula
  desc "CLI for the Podstack GPU cloud and inference platform"
  homepage "https://podstack.ai"
  version "1.5.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.1/podstack_darwin_arm64.tar.gz"
      sha256 "27e222821915ee6112e2a4369234accda9ef7d526a4f7401b90fa9856d195b74"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.1/podstack_darwin_amd64.tar.gz"
      sha256 "0c073975327f350f572c8bb04e33102f9fcf9b24837ef6be9e4268080b9b7f15"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.1/podstack_linux_arm64.tar.gz"
      sha256 "4b7714ad13d56fa66489becb1a19cf73c28540be205c5917fefd54ec1ae9775c"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.5.1/podstack_linux_amd64.tar.gz"
      sha256 "ff5522b5ffb8491473f66e208bbeb92ce743d61cb2b5663bf495b15c20a9b9ac"
    end
  end

  def install
    bin.install "podstack"
  end

  test do
    assert_match "1.5.1", shell_output("#{bin}/podstack version")
  end
end
