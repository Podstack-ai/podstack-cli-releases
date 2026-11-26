class Podstack < Formula
  desc "CLI for the Podstack GPU cloud and inference platform"
  homepage "https://podstack.ai"
  version "1.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.1.0/podstack_darwin_arm64.tar.gz"
      sha256 "ec5eb1eb1d81a6190c8b28475f7a2dbdb0bf4119c48925e8283cbb0355183e6f"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.1.0/podstack_darwin_amd64.tar.gz"
      sha256 "63aa331364320b7775917d510d63a9b9535861cf0eaf0d6f3147834b7d2938f4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.1.0/podstack_linux_arm64.tar.gz"
      sha256 "960a14e89c3541a8c060400410e0f49e5dd01394371574180a552a9866870d00"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.1.0/podstack_linux_amd64.tar.gz"
      sha256 "188237a33f681944f19e8d6da86ec5e0702b8a50684b488ae7d2de06375bff8d"
    end
  end

  def install
    bin.install "podstack"
  end

  test do
    assert_match "1.1.0", shell_output("#{bin}/podstack version")
  end
end
