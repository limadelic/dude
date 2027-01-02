require_relative 'claude_send_stub'
require_relative 'claude_bg_stub'
require_relative 'claude_respawn_stub'
require_relative 'claude_restart_stub'
require_relative 'claude_rm_stub'
require_relative 'claude_stop_stub'
require_relative 'claude_trust_stub'
require_relative 'claude_broken_stub'
require_relative 'security_stub'

module ClaudeStubHelpers
  DOTMATCH = File::FNM_DOTMATCH
  include ClaudeSendStub
  include ClaudeBgStub
  include ClaudeTrustStub
  include ClaudeBrokenStub
  include ClaudeRespawnStub
  include ClaudeRestartStub
  include ClaudeRmStub
  include ClaudeStopStub
  include SecurityStub

  def write_claude(name)
    agents = fixture_json(name, 'agents') || '[]'
    write_bin('all.json', agents.gsub('$HOME', @home))
    live = fixture_json(name, 'live') || '[]'
    write_bin('live.json', live.gsub('$HOME', @home))
    write_stubs
  end

  def write_stubs
    write_bin('bg.sh', bg_stub, 0o755)
    write_bin('send.rb', send_stub, 0o755)
    write_bin('stop.rb', stop_stub, 0o755)
    write_bin('respawn.rb', respawn_stub, 0o755)
    write_tools
  end

  def write_tools
    write_bin('rm.rb', rm_stub, 0o755)
    write_bin('trust.rb', trust_stub, 0o755)
    write_bin('claude', claude_stub, 0o755)
    write_bin('security', key_stub, 0o755)
    write_shims
  end

  def write_shims
    write_bin('live.rb', live_stub, 0o755)
    write_bin('nice', "#!/bin/sh\n", 0o755)
    write_bin('xvcd', "#!/bin/sh\necho 'the guide is open'\n", 0o755)
  end

  def write_bin(file, text, mode = 0o644)
    path = File.join(@bin, file)
    File.write(path, text)
    File.chmod(mode, path)
  end

  def write_logs(name)
    fixture_ids(name).each { |id| touch_log(id) }
  end

  def touch_log(id)
    dir = File.join(@home, '.claude', 'projects', 'fixture')
    FileUtils.mkdir_p(dir)
    FileUtils.touch(File.join(dir, "#{id}.jsonl"))
  end

  def fixture_ids(name)
    %w[agents live].flat_map { |kind| job_ids(name, kind) } + dude_ids
  end

  def job_ids(name, kind)
    JSON.parse(fixture_json(name, kind) || '[]').flat_map do |row|
      row.values_at('sessionId', 'id').compact
    end
  end

  def dude_ids
    rows = roster_files.flat_map { |path| roster_rows(path) }
    rows.reject { |row| row['silent'] }.map { |row| row['id'] }.compact
  end

  def roster_files
    Dir.glob(File.join(@home, '**', '{roster,silos}.json'), DOTMATCH)
  end

  def roster_rows(path)
    JSON.parse(File.read(path)).then { |r| r['dudes'] || r['silos'] }.values
  end

  def fixture_json(name, kind)
    path = DudeGrammar.roster_json(name, kind)
    File.read(path).tap { log_fixture("@roster:#{name}", path) } if path
  end

  def claude_stub
    live = File.join(@bin, 'live.rb')
    <<~SH
      #!/bin/sh
      case "$*" in
        "agents --all --json") '#{live}' '#{File.join(@bin, 'all.json')}' ;;
        "agents --json") '#{live}' '#{File.join(@bin, 'live.json')}' live ;;
        "stop "*) echo "$*" >> '#{File.join(@bin, 'claude.log')}'; '#{File.join(@bin, 'stop.rb')}' "$@" ;;
        "rm "*) echo "$*" >> '#{File.join(@bin, 'claude.log')}'; '#{File.join(@bin, 'rm.rb')}' "$@" ;;
        "respawn "*) echo "$*" >> '#{File.join(@bin, 'claude.log')}'; '#{File.join(@bin, 'respawn.rb')}' "$@" ;;
        "-p "*) '#{File.join(@bin, 'send.rb')}' "$@" ;;
        *--bg*) echo "$*" >> '#{File.join(@bin, 'claude.log')}'; '#{File.join(@bin, 'trust.rb')}' "$@" && '#{File.join(@bin, 'bg.sh')}' "$@" ;;
        #{restarts}
        *) echo "$*" >> '#{File.join(@bin, 'claude.log')}'; echo '[]' ;;
      esac
    SH
  end

  def live_stub
    <<~RB
      #!/usr/bin/env ruby
      require 'json'
      rows = JSON.parse(File.read(ARGV.fetch(0), encoding: 'UTF-8'))
      files = Dir.glob('#{@home}/.claude/jobs/*/state.json')
      jobs = files.map { |f| JSON.parse(File.read(f, encoding: 'UTF-8')) }
      rows.each do |row|
        sid = row['sessionId']
        job = sid && jobs.find { |j| j['sessionId'] == sid }
        row['name'] = job['name'] if job && job['name']
      end
      puts JSON.generate(rows)
    RB
  end
end
