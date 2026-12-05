class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.9"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "6e04c937e678c3c443dc1e5f9862335b82b54e83d82dd9fda9e6ab148fadc194"
    sha256 cellar: :any_skip_relocation, monterey: "c760b7ca5d514f8fcad814f9f6b0a99b94606d605055c6c7910f2db5c999adf4"
    sha256 cellar: :any_skip_relocation, arm64_linux: "5d737a21271d8f561d033f7526a0046cf2eb6dd9a1569e4fd096c09967c5d1b4"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "1985bc9b8e87aa8487282604a20c7f8b381e5700174c8a9051391d3baca27ad3"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.9/koinon-darwin-arm64"
      sha256 "cace9ae3ba491aaa147cfda65491156255b3fdbcd8ef933c914238d66769fd96"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.9/koinon-darwin-amd64"
      sha256 "74065355106be225fdd65c24d62e430da779ea97ea5d92cc89e906b2de8e533d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.9/koinon-linux-arm64"
      sha256 "aa76ffa723ebfc2dd9dd67dc2d98753c123ea530de05939eb58620c398c29ff7"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.9/koinon-linux-amd64"
      sha256 "9536b2747166916581a94c6470170fdd4be590b60c30f23bbc777276703ecd51"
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
