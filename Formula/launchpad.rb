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
  version "1.2.1"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.2.1/launchpad_1.2.1_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "cbf843fe2aa9e93cc943f7b6ec72ca7b7538b8f7b181b3196956dec5fb8a3fd3"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.2.1/launchpad_1.2.1_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "66ea0e7b60fec51afd8f258fa9a067ef7c5aad81641047d8a26178dd7baa0179"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
