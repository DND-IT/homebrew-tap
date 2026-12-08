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
  version "1.5.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.5.0/launchpad_1.5.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "62197a7bcccb029b879cf9f14c06a68d3becdcc6bd45a5e1fd7e03ba20a755eb"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.5.0/launchpad_1.5.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "10b0d552529ec676d8e98e0411bb37e7c7e4c8c3d50703a11bde1bd6a1180e46"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
