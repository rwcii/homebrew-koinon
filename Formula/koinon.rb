class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.4"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "3033534020c274b2b5e4e1b91458e08be494ffa06e2814503c044177c960e06f"
    sha256 cellar: :any_skip_relocation, monterey: "4cb41b94f38e337f896b54b3d6405045f7795cde8cdadf438a93ee80f340dc98"
    sha256 cellar: :any_skip_relocation, arm64_linux: "11130284173a74a940a671ecd672c723671f602768d4afee7a6f48043fa8cecd"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "b4edf18a806565e0af7d109b4aa930107f38e42876cf1b1d2f56cda10880247b"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.4/koinon-darwin-arm64"
      sha256 "58725978009f8f16ec5b33214a0224034992869e9b51bee2d4a1446067645c0b"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.4/koinon-darwin-amd64"
      sha256 "735626f0e4cf516de68e4d6ce7e51270a91ca84d45a1b69bf9c9377bb69b166c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.4/koinon-linux-arm64"
      sha256 "cc21405d06ec64a0629c88182622e7c22f65a67487d0f9a84f9a3d1274e58469"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.4/koinon-linux-amd64"
      sha256 "030085a5b542735bd6ba28959349c6f645b6eaf628eff32874311d52549059e1"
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
