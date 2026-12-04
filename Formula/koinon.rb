class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.8"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "494857e038a582d0cc129dc0be23e054a3f505ae7510c6ee0b981cc6282393a9"
    sha256 cellar: :any_skip_relocation, monterey: "74099b14a58143bf0c7ebd760e96d0bb9a84d90e41d42896b82a7d732cf1250a"
    sha256 cellar: :any_skip_relocation, arm64_linux: "5042929754b5346b4e9687b8a244d71768252e1da60fe095820e79876311387a"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ff4e231257c8efe0c6107e964cec9fc10164600341e64c6b12c7f84de0942e7e"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.8/koinon-darwin-arm64"
      sha256 "e30cb808897bb07c3038fe000e98218604f41b199c39f5939a24d5330fe8e4a5"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.8/koinon-darwin-amd64"
      sha256 "0e3cc185d9991641993059a59f40995bc9a117a13aa2773b5532328e92056a46"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.8/koinon-linux-arm64"
      sha256 "342ca0ba8726e59ca4d0059b48aa16d445aef3ce98084fd45b55f0ca914addef"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.8/koinon-linux-amd64"
      sha256 "3648062e48c1ace7c0bd65dee843dac983673bb04c825b261e7f72bbb581a789"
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
