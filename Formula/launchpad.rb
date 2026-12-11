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
  version "1.7.0"

  depends_on "gh"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/DND-IT/launchpad/releases/download/1.7.0/launchpad_1.7.0_darwin_arm64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "4250d0f57b220783fbc0654cad0539f26979d3674a37dec9a27eaa9715ff1ec4"
    else
      url "https://github.com/DND-IT/launchpad/releases/download/1.7.0/launchpad_1.7.0_darwin_amd64.tar.gz",
          using: GhReleaseDownloadStrategy
      sha256 "8602c78d47b4e2ea3ce8064a5a2beee86c285748b10888602cc5094b0d0e870c"
    end
  end

  def install
    bin.install "launchpad"
  end

  test do
    system bin/"launchpad", "--version"
  end
end
