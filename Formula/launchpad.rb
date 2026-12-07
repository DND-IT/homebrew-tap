class GhReleaseDownloadStrategy < AbstractDownloadStrategy
  def fetch(timeout: nil)
    gh_bin = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].find { |p| File.exist?(p) }
    raise "gh CLI not found. Run: brew install gh" unless gh_bin

    filename = File.basename(@url)
    cached_location.dirname.mkpath
    safe_system gh_bin, "release", "download", version.to_s,
                "--repo", "DND-IT/launchpad",
                "--pattern", filename,
                "--output", cached_location.to_s
  end

  def cached_location
    @cached_location ||= HOMEBREW_CACHE/File.basename(@url)
  end

  def clear_cache
    cached_location.unlink if cached_location.exist?
  end
end

class Launchpad < Formula
  desc "Launchpad CLI — deploy apps to the PaaS platform"
  homepage "https://github.com/DND-IT/launchpad"
  version "1.0.1"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.0.1/launchpad_1.0.1_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "e1137b0db5f270be7d516240aeae3edf56f963c6e9425c9d59fa2ddabc3952bc"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.0.1/launchpad_1.0.1_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "869e2df5c737db329ca3857b58972979d88914807ee3603539c1399dd6307ebf"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
