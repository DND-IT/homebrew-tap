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
  version "1.12.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.12.0/launchpad_1.12.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "bb6125c6ea72193e3d87bd731b97137928e5c330766b52065d7e4a4d2848fc83"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.12.0/launchpad_1.12.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "597adda0627fe2b359c590b5ac2607787ce89dfb7bdf116e15f11aadebea158e"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
