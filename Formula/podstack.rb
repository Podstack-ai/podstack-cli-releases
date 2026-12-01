class Podstack < Formula
  desc "CLI for the Podstack GPU cloud and inference platform"
  homepage "https://podstack.ai"
  version "1.4.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.4.0/podstack_darwin_arm64.tar.gz"
      sha256 "eeeb1a8c29e9c80c707cebffd973949d54e51c268a0ae5e503fc2921eced8258"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.4.0/podstack_darwin_amd64.tar.gz"
      sha256 "e00a7508855ea58ef39be54aaf6d5869a7a4903e67e829d800290c25ff2bd65f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.4.0/podstack_linux_arm64.tar.gz"
      sha256 "5243acf881392f3fe9e8776307db8c287e809cbc7d680ea97dda24c96b3d2fef"
    end
    on_intel do
      url "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v1.4.0/podstack_linux_amd64.tar.gz"
      sha256 "753ed53df022fee24522ed38413860b45aa7c8d638c76957416f70e5199f29e3"
    end
  end

  def install
    bin.install "podstack"
  end

  test do
    assert_match "1.4.0", shell_output("#{bin}/podstack version")
  end
end
