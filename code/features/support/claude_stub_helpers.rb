require_relative 'azor_stub'
require_relative 'claude_bg_stub'
require_relative 'claude_respawn_stub'
require_relative 'claude_stop_stub'

module ClaudeStubHelpers
  include AzorStub
  include ClaudeBgStub
  include ClaudeRespawnStub
  include ClaudeStopStub

  def write_claude_stub(name)
    write_bin('all.json', fixture_json(name, 'agents').gsub('$HOME', @home))
    live = fixture_json(name, 'live') || '[]'
    write_bin('live.json', live.gsub('$HOME', @home))
    write_scripts
  end

  def write_scripts
    write_bin('azor', azor_stub, 0o755)
    write_bin('bg.sh', bg_stub, 0o755)
    write_bin('stop.rb', stop_stub, 0o755)
    write_bin('respawn.rb', respawn_stub, 0o755)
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
        "stop "*) '#{File.join(@bin, 'stop.rb')}' "$@" ;;
        "respawn "*) '#{File.join(@bin, 'respawn.rb')}' "$@" ;;
        *--bg*) '#{File.join(@bin, 'bg.sh')}' "$@" ;;
        *) echo '[]' ;;
      esac
    SH
  end
end
