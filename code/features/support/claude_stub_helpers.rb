module ClaudeStubHelpers
  def write_claude_stub(name)
    write_bin('all.json', fixture_json(name, 'agents').gsub('$HOME', @home))
    write_bin('live.json', fixture_json(name, 'live') || '[]')
    write_bin('claude', claude_stub, 0o755)
  end

  def write_bin(file, text, mode = 0o644)
    path = File.join(@bin, file)
    File.write(path, text)
    File.chmod(mode, path)
  end

  def fixture_json(name, kind)
    path = File.join(DudeGrammar::FIXTURES, "#{name}.#{kind}.json")
    File.read(path) if File.exist?(path)
  end

  def claude_stub
    <<~SH
      #!/bin/sh
      case "$*" in
        "agents --all --json") cat '#{File.join(@bin, 'all.json')}' ;;
        "agents --json") cat '#{File.join(@bin, 'live.json')}' ;;
        *) echo '[]' ;;
      esac
    SH
  end
end
