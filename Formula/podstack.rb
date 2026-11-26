class Podstack < Formula
  desc "CLI for the Podstack GPU cloud and inference platform"
  homepage "https://podstack.ai"
  version "1.2.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.2.0/podstack_darwin_arm64.tar.gz"
      sha256 "46cb368353e3e57afbd186712c00700362ff750119e315232d64e7a5cefac0aa"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.2.0/podstack_darwin_amd64.tar.gz"
      sha256 "73e96324f2b62738efbe2c69cd1d1a2c9d842e8a1ecde721c9f1c549b867238f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.2.0/podstack_linux_arm64.tar.gz"
      sha256 "3e86f17b71cc5f9857d80601df79892d99ddc26593d4df7519fd9f84bb6bebc6"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.2.0/podstack_linux_amd64.tar.gz"
      sha256 "ac0fed38e467b26efed65e0de4137c0eaae90c2f4a4883058fe12dfc52ebeac8"
    end
  end

  def install
    bin.install "podstack"
  end

  test do
    assert_match "1.2.0", shell_output("#{bin}/podstack version")
  end
end
