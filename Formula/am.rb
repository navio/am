class Am < Formula
  desc "Lightweight CLI tool for managing shell aliases"
  homepage "https://github.com/navio/am"
  url "https://github.com/navio/am/archive/refs/tags/v1.2.1.tar.gz"
  sha256 "ac1b1e79a3a29bd9ff5d6cc728086e44f730050431a58761d329e0151cf01b37"
  license "MIT"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(
      output: bin/"am",
      ldflags: "-X github.com/navio/am/cmd.version=#{version}",
    )
  end

  def caveats
    <<~EOS
      To enable auto-sourcing of aliases, run:
        am init

      Then reload your shell configuration, for example:
        source ~/.zshrc                     # zsh
        source ~/.bashrc                    # bash
        source ~/.config/fish/config.fish   # fish
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/am --version").strip
    assert_match "Alias Manager", shell_output("#{bin}/am --help")
  end
end
