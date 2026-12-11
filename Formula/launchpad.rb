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
  version "1.6.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.6.0/launchpad_1.6.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "1b0820f2d269e63da47ea90cd88432f6374888de22f22b3b2b6e0d1e9a1a0442"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.6.0/launchpad_1.6.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "16fef01d7da33cca03777baf846d3828b88acef4ace6bd6b1684d9ef71da05e4"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
