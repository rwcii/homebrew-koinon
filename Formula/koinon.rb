class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.18"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "0e5d4d8925acf0010ba5175b3ee3372d89438f2e425c7efb1ede6a50b4509f5a"
    sha256 cellar: :any_skip_relocation, monterey: "b99d74d6921a79630f0d6e23a5e92a9e15fa76466e3cdb01f2e238e25d771ed1"
    sha256 cellar: :any_skip_relocation, arm64_linux: "cb875878724f527df1f7dcdc53a22eee02cf76c6e0a18238df2bb7fe5b17fe32"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "aed490b8e7ef5380d071c89932f257a7bc8127ce18508da256dfeb9935a85c5d"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.18/koinon-darwin-arm64"
      sha256 "d814ba60cd909ef53a6f8c78383235d84552d4a4672a184cce1ff71407239896"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.18/koinon-darwin-amd64"
      sha256 "ddad29a877cbcb9f51e978c2a955b70d5e7e96d48f428b6f31ba332369f46a58"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.18/koinon-linux-arm64"
      sha256 "96ff59e389bd8828f4b1fb8fbda62267de6ec9cba433632a1bb45c98638ee2ad"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.18/koinon-linux-amd64"
      sha256 "d489de6c4d35a96549b26799fa39a0495dae882a8e904e1fe5ad7d4cbe3c6c78"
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
