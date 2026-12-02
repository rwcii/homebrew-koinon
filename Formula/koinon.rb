class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.7"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "4357836acdba96a5f05b792d16ec9ede966eddd383f13df0a18d3fb8c15d8760"
    sha256 cellar: :any_skip_relocation, monterey: "66c303b918cd7373e90ff283a40da31953f506af420f57de2e6bfd7eaaac5023"
    sha256 cellar: :any_skip_relocation, arm64_linux: "820eb4ad6a048f058b469631b7b48a60e311421960872add0b1a70f71dd84ddd"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "e166326cd9628d32d42e7402a18fa8f3d76b641dfebc7074ca127f2cac7a55b6"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.7/koinon-darwin-arm64"
      sha256 "172f0d14fe907a534fd62be6bb551e390fea0f83efec4387f3f0c77b4463a2e9"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.7/koinon-darwin-amd64"
      sha256 "3d15d9e517c42881e5379804bc7f373463e214a388f308e76e0131f50b9b7aef"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.7/koinon-linux-arm64"
      sha256 "9d11e32a87b97e99bcd6e570336d9d204b028770b41ccab99731bb8867831e59"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.7/koinon-linux-amd64"
      sha256 "3912c6cb59e2e253ae02031caeb399a73a8fb280f910c028ce51e51c5508b7e5"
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
