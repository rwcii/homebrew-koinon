class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.15"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "2fd82e7d4f1d7855daf3d3c84e45f6ee79893206be1b772c184028ec8d149491"
    sha256 cellar: :any_skip_relocation, monterey: "39a7a2738d525e49b3d3e10fbb2ec00e32853cd890aa8d26ad9d08965c7bfc6b"
    sha256 cellar: :any_skip_relocation, arm64_linux: "deea8cf781060c79d89e99d64ca38501683ad0ae8f0a9978355a18fb55114cc3"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "7710bbaea0b8b3ea75e5875ce7d32b363630c3161ff337169872ec0f654141ad"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.15/koinon-darwin-arm64"
      sha256 "83e117e4cc294978360c5461c6697f1c35de2128e1aa11da791bb5427265bb2b"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.15/koinon-darwin-amd64"
      sha256 "eb36c8e40801a56a22adff85f128523bcba07e0f85ee6c0db279bedb9638cc54"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.15/koinon-linux-arm64"
      sha256 "966a76de53db76b99c0b09e1d0993bd240314ce71b07340779797694e95e853e"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.15/koinon-linux-amd64"
      sha256 "28ece993f31ec32293b5495adbb339b6cafc9425d28b7577079cb7eb5fbc16eb"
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
