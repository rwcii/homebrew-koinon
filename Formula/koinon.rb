class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.11"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "4d6b0ba8f05c5e9acd60b1aa58a1a1839b6bbf1fa05e64d447278e5c2871f41a"
    sha256 cellar: :any_skip_relocation, monterey: "b27845f4d39ce6b2ae010302a2c88cdbfeff2d7efd3fe5a488940c0b7533344e"
    sha256 cellar: :any_skip_relocation, arm64_linux: "4eeef443aa3b1e471bc8593265827e1c2a5b365d4d9b9341a845fea9548c955a"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0b4d0e2b576c35e6e8615a4e6759a3043ff850a39b495cdb77dc73ab6ebb8b35"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.11/koinon-darwin-arm64"
      sha256 "df3ec80ece5369765087b48d48f7cccecdaf1a96494eedc596277c568c677576"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.11/koinon-darwin-amd64"
      sha256 "7d7379a6e894fa8e332805422a86065f37177ad418073252c78c42c2e07f94b1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.11/koinon-linux-arm64"
      sha256 "655002cef393691a9d98676670677820d1c8ea37626e3785667afbde00201c38"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.11/koinon-linux-amd64"
      sha256 "eb87dda60e8d91ee21c5fcf4c8fe533b42059b9e0a7ee6e1093fc4625461e3d2"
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
