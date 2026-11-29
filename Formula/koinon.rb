class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.5"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "67008bfa994cb2062a2a840cd40b3630cec0212e8cbeef07954d8898e12d5081"
    sha256 cellar: :any_skip_relocation, monterey: "62731ff3442b5383c88a2ccdf97729d8af6243dc3c2bf593a603d0f6de8f9a9d"
    sha256 cellar: :any_skip_relocation, arm64_linux: "83986c0dc085f9371f9ae24da5e739bf1331cd164f629b57a2a54ec5822d61df"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "c0b7738b69197210afa6e367a592b8a59dd7d2fd9a87937dd229b3a24c31626f"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.5/koinon-darwin-arm64"
      sha256 "dc12485cf97c47480d91ca25f1a77ca8c610c99f0dbfb5949dd0b11b935fb43e"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.5/koinon-darwin-amd64"
      sha256 "b158a8f6bcbe0af5ba8fab413420a70b4fc485bfd09b82809211f8c3dafb94b9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.5/koinon-linux-arm64"
      sha256 "10b7a6ad525c164216536327c634c4716d277768d10449448410269334b74418"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.5/koinon-linux-amd64"
      sha256 "ca62ef58aa8d84fc868b18f127d74528770c77b2276f740ad0fb0c56e909ed66"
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
