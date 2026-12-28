class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.17"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "64c8e7d52f791f1665a976cb948aa16340dc9a08b924145e1bfd08373b12ea72"
    sha256 cellar: :any_skip_relocation, monterey: "cf29ec81202b9fbb816d0a6652a00fa589b940a2f9b0f8ef5dbf08db2dd766af"
    sha256 cellar: :any_skip_relocation, arm64_linux: "6b551b251e75d5da213a3a4f3ce364d1268a1b88e08f5cb2476a9dee6ead0c25"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "a15bee779d997f554d9194a02ad01f7ada643a4e6f8f0daeb52abb2be3f3e460"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.17/koinon-darwin-arm64"
      sha256 "e7ea4f7410dea261e480c772853150ab314087384b9509da2d97626266447e77"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.17/koinon-darwin-amd64"
      sha256 "a9dfa72b8b2c4591f681f6875f19f919977df89bb65f85efc522e777f1246813"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.17/koinon-linux-arm64"
      sha256 "c817ca95ccfc9e3f7980caca2c4d05db169c63f3db23b25f8c5a282989059ed1"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.17/koinon-linux-amd64"
      sha256 "8f04c20efb120a91dbacbed0078c03b3278cda309b49554aa616162f56ee9ba4"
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
