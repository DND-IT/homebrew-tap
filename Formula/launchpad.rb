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
  version "1.11.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.11.0/launchpad_1.11.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "125ca867a6c0a3c4303ebd1e0b717013bb4186084efed3789737dfb96505cd2f"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.11.0/launchpad_1.11.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "441edb0f4ab110c7fe6eaab837301afaf6a135cf397ffbb6d352403e4b13d279"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
