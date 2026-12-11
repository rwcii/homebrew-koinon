class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.12"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "020f3149eacba0a2a2368ccf533dbb5b001f1926627451d6a576e1f6a30694dd"
    sha256 cellar: :any_skip_relocation, monterey: "c3445eb1e4ddd48c4236e57e7ee3ef354942c482e15a53e45513ffc4e6c9571e"
    sha256 cellar: :any_skip_relocation, arm64_linux: "813d14fc31c270d4b23ae2376153a9e6ad5f22a61e71790ddea28eb4cedbe443"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "bb5acd5fc7c7b7a4bbdad3e91f8280f3a39afe23c1e77c4a19f7dc462defca44"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.12/koinon-darwin-arm64"
      sha256 "ed92b88adca0f26c75511f5b122d6d472e0f469957e97325123c7da38dc034bc"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.12/koinon-darwin-amd64"
      sha256 "e385427cfadb77a5313749fcf66d8c01ed09645d6b81a9dd7f8b2a3e11154a0a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.12/koinon-linux-arm64"
      sha256 "5c49444860b121cf0184121d78a047085d63ac4382c80fbf838979eb175463ca"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.12/koinon-linux-amd64"
      sha256 "802a6efb70c3cad43033dd78a803d8ba0b46a0c2a9038d5b9ce8473480cd0bc9"
    end
  end

  def install
    bin.install Dir["koinon-*"].first => "koinon"
  end

  # The caveats say first what the person must do, in the action line, then each command on
  # its own line: the expanded opt_bin path would break a wrapped sentence (PDR 003, Decision 6).
  # koinon install --plan reads this machine and prints only the steps that it still needs;
  # it changes nothing (#551). Homebrew keeps the person's PATH, where the agents' CLIs are,
  # in HOMEBREW_PATH. When the plan cannot run or check everything, the fixed steps show. A
  # current installation has no steps, so it shows the plan's sentence alone (#561).
  def caveats
    plan = begin
      require "open3"
      out, _err, status = Open3.capture3({ "PATH" => ENV.fetch("HOMEBREW_PATH", ENV.fetch("PATH", "")) },
                                         "#{opt_bin}/koinon", "install", "--plan")
      out if status.success? && !out.strip.empty?
    rescue StandardError
      nil
    end
    action = "ACTION REQUIRED: to finish the Koinon installation, run these commands, in order:\n"
    about = "koinon install starts the daemon; at a terminal it offers to set up each agent it finds.\n"
    current = "The Koinon installation is current."
    done = plan&.strip == current
    text = if done
      "#{current} No action is required.\n"
    elsif plan
      steps = action + plan.lines.map { |line| "  #{line}" }.join
      steps += about if plan.lines.any? { |line| line.split[1] == "install" }
      steps
    else
      fixed = action + <<~EOS.gsub(/^/, "  ")
        #{opt_bin}/koinon install
        #{opt_bin}/koinon maintainer secret set
      EOS
      fixed += about + <<~EOS
        To set up an agent family later, run its command:
          #{opt_bin}/koinon install --agent claude
          #{opt_bin}/koinon install --agent codex
          #{opt_bin}/koinon install --agent agy
          #{opt_bin}/koinon install --agent opencode
          #{opt_bin}/koinon install --agent grok
      EOS
      if OS.mac?
        fixed += <<~EOS
          A --system install keeps a copy. Upgrade it after each brew upgrade with:
            #{opt_bin}/koinon install --system
        EOS
      end
      fixed
    end
    unless done
      text += <<~EOS
        Then make sure that no step is left:
          #{opt_bin}/koinon install --plan
      EOS
    end
    text + <<~EOS

      To upgrade Koinon later:
        brew update
        brew upgrade koinon
        koinon version
      The install links its binary to the formula's opt path, so the daemon restarts
      on the newly linked binary. The restart ends the dashboard login; for a new link:
        koinon dashboard
    EOS
  end

  test do
    assert_match "\"version\": \"v#{version}\"", shell_output("#{bin}/koinon version")
  end
end
