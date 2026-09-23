# Homebrew formula. Install with:
#   brew tap Trevor-crypto243/tap
#   brew install claude-acct
#
# Until the tap exists, install straight from this file:
#   brew install --formula ./packaging/homebrew/claude-acct.rb
class ClaudeAcct < Formula
  desc "Switch between signed-in Claude Code accounts without re-logging in"
  homepage "https://github.com/Trevor-crypto243/claude-acct"
  url "https://github.com/Trevor-crypto243/claude-acct/archive/refs/tags/v1.0.0.tar.gz"
  sha256 :no_check
  license "MIT"

  depends_on "python@3.12" => :recommended

  def install
    bin.install "bin/claude-acct"
  end

  test do
    assert_match "claude-acct", shell_output("#{bin}/claude-acct --help")
  end
end
