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
  version "1.1.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.1.0/launchpad_1.1.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "b598301248a227ae19e938bab2fae1e5cdaffa0002a29d48c3142809c3dafbfc"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.1.0/launchpad_1.1.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "580fb53f5a2450fa510ffd32fc8a04265485bb34db14513f3a0a0a27d2293529"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
