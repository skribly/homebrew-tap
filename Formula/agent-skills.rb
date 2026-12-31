class AgentSkills < Formula
  desc "Portable skills for AI coding agents, with one installer"
  homepage "https://skills.skribly.pl/"
  url "https://github.com/skribly/agent-skills/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "c0fcec0714546c7f11556116a3632d0226600c9431014000452b8d5baab9c9b5"
  license "MIT"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on "node"

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"cli/agent-skills.mjs" => "agent-skills"
  end

  def caveats
    <<~EOS
      Put the skills where your coding agents look for them:
        agent-skills install --target all
      After "brew upgrade agent-skills", refresh them:
        agent-skills sync
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-skills --version")
    ENV["HOME"] = testpath
    system bin/"agent-skills", "list"
  end
end
