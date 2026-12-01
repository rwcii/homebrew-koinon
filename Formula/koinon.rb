class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.6"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "9d27956bba3eb57e1f95842bb7cb376d36e0dd8b0f322508c812d39e71451fad"
    sha256 cellar: :any_skip_relocation, monterey: "52c77379a21b6557e3ab6d786b16439a98687476181bb302c53240c18510dff3"
    sha256 cellar: :any_skip_relocation, arm64_linux: "42baaab0e7ec985ec4a70e5210b94632928c3640bb6d8356a2715949825be50d"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "2164d42a812a55d55f48d24bf60b36c5decfbb7b600e38e1279123e3973d720d"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.6/koinon-darwin-arm64"
      sha256 "237b6eab61f5f379afd6d276eb5d8196662ddba2659c0b4bd44ed2b0ac863070"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.6/koinon-darwin-amd64"
      sha256 "26f187e84a658a19e882c27b141e513ae2febbf4ea6038a0bbb59020fdfcd175"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.6/koinon-linux-arm64"
      sha256 "f5a782761cc5eedf723629d0492d541012d2c573abf4ad310a81bac920ccff4a"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.6/koinon-linux-amd64"
      sha256 "b818a86af4dd9b463cfcfa4b25740fd5f4e24826d90c0002fd09b5f0d3110bb6"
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
