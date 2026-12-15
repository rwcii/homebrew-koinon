class Koinon < Formula
  desc "Shared coordination and memory for local agent sessions"
  homepage "https://github.com/rwcii/koinon"
  license "MIT"

  bottle do
    root_url "https://github.com/rwcii/koinon/releases/download/v0.13.14"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "00e54f5f62c0db58d1932d5277f4481e22363bfb75bf1657c0476c1379b129cc"
    sha256 cellar: :any_skip_relocation, monterey: "1d24ab030a8c7046fe3999b9deec2000c31f8983a8414c7faca8cfb1fc976b02"
    sha256 cellar: :any_skip_relocation, arm64_linux: "dba0ef98532daf15ea537435deb48706bef9baaf963bac8df300b864287ad307"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "b983560ecaab9e107316d3d7dba5a444a1473c50435322b0eba764795bc1a501"
  end

  on_macos do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.14/koinon-darwin-arm64"
      sha256 "7676b7b5d4d21bfede722b3c0504a5b2d54b770fa675423b01a2cd05ad535440"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.14/koinon-darwin-amd64"
      sha256 "29ebc3ef8293ccd284e9df662c5f85d703147e3803abcc6e8bb9ac86944415c7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.14/koinon-linux-arm64"
      sha256 "100d0a4f6464a276091dde09116464d9c763de6683a44d66f417e7464f5d8bc5"
    end
    on_intel do
      url "https://github.com/rwcii/koinon/releases/download/v0.13.14/koinon-linux-amd64"
      sha256 "a173cccebb5919727a5e6538ec84d8fd3ea1e829a906523069e840764a496c03"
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
