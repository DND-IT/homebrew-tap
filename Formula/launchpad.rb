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
  version "0.47.1"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/0.47.1/launchpad_0.47.1_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "ced0a5c0c188cb9367bf25600c8466fddcb88d18716b2d48ba3bcc58b4884ca5"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/0.47.1/launchpad_0.47.1_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "df42c5d46c4257b5d378a4315e3e184123864ed2e430de40902820fc3aeacffc"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
