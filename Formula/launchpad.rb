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
  version "1.3.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.3.0/launchpad_1.3.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "e4c9b0fa04746cd3e5f3a4490c2cab72038cee74628a5e420cf6492de491ee44"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.3.0/launchpad_1.3.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "ea5f2524c03504cd0025007cd8cc1789d7ecb08e0c8933d80125b34ce0b39bf8"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
