class Golighthouse < Formula
  desc "Lighthouse, SEO site audit and AI agent-readiness checks for whole sites"
  homepage "https://github.com/schappim/golighthouse"
  url "https://github.com/schappim/golighthouse/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "ee5093ad8b5791538db8e6e6eb88c7633546c94fc8dc50daeba20a96c6748c84"
  license "MIT"
  head "https://github.com/schappim/golighthouse.git", branch: "main"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/golighthouse"
    generate_completions_from_executable(bin/"golighthouse", "completion")
    pkgshare.install "skills"
  end

  def caveats
    <<~EOS
      The agent-readiness checks need nothing else:
        golighthouse agent example.com

      Lighthouse needs Node.js and Chrome. golighthouse uses the ones on this
      machine when they are new enough, and otherwise downloads its own copies
      into its cache the first time you run scan or lighthouse. See what it
      will use, or do the downloads now:
        golighthouse doctor
        golighthouse setup

      An Agent Skills skill that teaches AI coding agents to use golighthouse is in:
        #{opt_pkgshare}/skills/golighthouse
      Link it for every agent that reads ~/.agents/skills:
        ln -s #{opt_pkgshare}/skills/golighthouse ~/.agents/skills/golighthouse
    EOS
  end

  test do
    require "socket"

    assert_match version.to_s, shell_output("#{bin}/golighthouse --version")

    # Everything below uses a throwaway cache and never leaves this machine.
    ENV["GOLIGHTHOUSE_HOME"] = (testpath/"cache").to_s

    checks = JSON.parse(shell_output("#{bin}/golighthouse checks --json"))["checks"]
    ids = checks.map { |c| c["id"] }
    %w[robotsTxt dnsAid markdownNegotiation contentSignals mcpServerCard webMcp x402].each do |id|
      assert_includes ids, id
    end

    # Bad usage is exit code 2, with the error as JSON when asked for.
    assert_match "needs a URL", shell_output("#{bin}/golighthouse agent --json", 2)
    assert_match "unknown check", shell_output("#{bin}/golighthouse agent example.com --only nope 2>&1", 2)

    # Scan a tiny local site: it has a robots.txt but no sitemap.
    server = TCPServer.new("127.0.0.1", 0)
    port = server.addr[1]
    thread = Thread.new do
      loop do
        client = server.accept
        path = client.gets.to_s.split[1]
        nil while client.gets.to_s.strip != ""
        if path == "/robots.txt"
          body = "User-agent: *\nAllow: /\n"
          client.print "HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: #{body.bytesize}\r\n" \
                       "Connection: close\r\n\r\n#{body}"
        else
          client.print "HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
        end
        client.close
      end
    end
    scan = JSON.parse(shell_output("#{bin}/golighthouse agent http://127.0.0.1:#{port} " \
                                   "--only robotsTxt,sitemap --json -q"))
    found = scan["agent"]["checks"]["discoverability"]
    assert_equal "pass", found["robotsTxt"]["status"]
    assert_equal "fail", found["sitemap"]["status"]
    assert_predicate found["sitemap"]["fix"], :present?
    thread.kill

    # The MCP server lists its tools over stdio.
    reply = pipe_output("#{bin}/golighthouse mcp", '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' + "\n", 0)
    assert_match "agent_scan", reply
  end
end
