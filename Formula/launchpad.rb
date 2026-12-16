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
  version "1.10.1"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.10.1/launchpad_1.10.1_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "94bb92f6a6f490be0fa9b6a74d83396c2f0c761d317c9a5f8675fd80d05f8087"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.10.1/launchpad_1.10.1_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "4409b6f3e0fbd27f6e1d0ef778f5ce0b142208dc0cbc387752babe16d423a6a9"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
