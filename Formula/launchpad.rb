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
  version "1.0.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.0.0/launchpad_1.0.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "63c92af335118940a1f32b97d4542c49588ec6baa667a70aa4bd8afd9177bae5"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.0.0/launchpad_1.0.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "2c8a3ee0b7712bda8207d8ad4c8c2434bb5d91633201175ede7b745f07fea5f2"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
