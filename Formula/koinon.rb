class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.10"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "835114e0938c4d81c3f5156708d0413e51fa2991aac142a5655c98b052993a68"
    sha256 cellar: :any_skip_relocation, monterey: "ecb296ffd53b39c4fe7e6e9aaf73cbb3a43331d8cd49e29f5ab509f327720837"
    sha256 cellar: :any_skip_relocation, arm64_linux: "3f52ea1bacb714f64d4bacf0cba241cc57a9be5c8e4cec46fceacb308ce9dff7"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "3788b0c39a73d34280bc7257ca5999b51f6491e8bb763a74b066373cdb207c60"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.10/koinon-darwin-arm64"
      sha256 "1e12ba59b0d6ccdfde93652252b4310fcb38456d38d2fd681e39eec7efb773f9"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.10/koinon-darwin-amd64"
      sha256 "cdaa666d3fc6e7c0fbdb91f59737fabc87d544cb0159b143f9a2e5ef41b12a64"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.10/koinon-linux-arm64"
      sha256 "4ce82828deb1ec997f735a52ed667229dfc69ea576cc1c5513f95a527bbc294c"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.10/koinon-linux-amd64"
      sha256 "04832cfe198090b6da7744ff6e95cbcb283dc2cfabe12aff09d314108893cabd"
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
