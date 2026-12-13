class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.13"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "3deef40fd1d8707a15381b86b041cdf26bb6d6b05a6e06509a7d341b69529d89"
    sha256 cellar: :any_skip_relocation, monterey: "2b8d9838ff4a49837d56806d83e8058b6170ac4a3487b64aca3bccf1ebc33bef"
    sha256 cellar: :any_skip_relocation, arm64_linux: "39d3778c93ae6ac999ab14b95e54bb93a308c023e6db46f3e95313993e9a7910"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "2943c5b37d93b0f5f0af466565ee384e8783ba0a216b0fc18a8d74ee6a12874d"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.13/koinon-darwin-arm64"
      sha256 "28782241f75e738372ab6df3501f2eb1e1fac9b67e94b75c984a997dbf6eeced"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.13/koinon-darwin-amd64"
      sha256 "db143e3dfac98917c1fa7984b89216865e6b095c2366664662482661ab6b41ee"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.13/koinon-linux-arm64"
      sha256 "0d1a1b95a2c7c3e3f7a785d35174a49c758ef2e0409039e281c4cccc1cb6fe34"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.13/koinon-linux-amd64"
      sha256 "907d212b3d1b5c814d0c49f3f4e5aff3f84e081092adc284facc4748ecb478b1"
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
