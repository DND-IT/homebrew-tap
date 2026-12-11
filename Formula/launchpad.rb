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
  version "1.7.1"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.7.1/launchpad_1.7.1_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "e2dece656540461fa852cd7f51e31b312fa75805ec30cbac364e35c6fc350cf2"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.7.1/launchpad_1.7.1_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "d956086f7909c5b1600c6d3d2f6cb2d1f7ce473d8b841c556fbafece6611f465"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
