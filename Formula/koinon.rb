class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.19"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "90ea26404592778710a489c6cae34626c3bcc10802323ff133b7dc4aa56ad7e6"
    sha256 cellar: :any_skip_relocation, monterey: "fe418355e4245ad06b1eef69022acfb3f26c2bf7ad77dea931b6fcd0da253766"
    sha256 cellar: :any_skip_relocation, arm64_linux: "e4d1b5a13b2891f43452a166b91b68ae0e38151a3d2721a1d54315da820388a6"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "2370c0648787f133c2d8d0541539ce6505bee922af1fe421a4351ea07299c1f7"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.19/koinon-darwin-arm64"
      sha256 "c6435aa4c68f38c08499cf8abf0229dbef876d3fb28ee9b1defba720d0fe9b1a"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.19/koinon-darwin-amd64"
      sha256 "8f43adc9de31a71b6e9c779bb96feb69d6e79f0bce1a6f72df66ebffbb3b72e7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.19/koinon-linux-arm64"
      sha256 "784bd3aad4e9e191f616ba0bc2222057ddba361c608c27cce35ccb609c1db14a"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.19/koinon-linux-amd64"
      sha256 "4b410af40aa09be9f9281d7aa7aff1aa1e072db3b25e00ed26910c28d2d760ab"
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
