class GhReleaseDownloadStrategy < AbstractDownloadStrategy
  def fetch(timeout: nil)
    gh_bin = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].find { |p| File.exist?(p) }
    raise "gh CLI not found. Run: brew install gh" unless gh_bin

    filename = File.basename(@url)
    cached_location.dirname.mkpath
    system_command! gh_bin, args: ["release", "download", version.to_s,
                                   "--repo", "DND-IT/launchpad",
                                   "--pattern", filename,
                                   "--output", cached_location.to_s]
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
  version "1.8.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.8.0/launchpad_1.8.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "46f60caee82c4a7ddd9056967b45da47eacd7d7019d57584c6967c90c2cabe29"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.8.0/launchpad_1.8.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "63eac7d6b02fd6cdb4f06e5c31af6452731a27b7599c88ce663e28545ba0b9bc"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
