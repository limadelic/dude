module ClaudeBgStub
  SESSION = '1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d'

  def bg_stub_silent
    <<~RUBY
      #!#{RbConfig.ruby}
      puts 'backgrounded · 1a2b3c4d · silent'
    RUBY
  end

  def bg_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'
      require 'fileutils'

      home = ENV.fetch('HOME')
      exit 1 if home == '#{Dir.home}'

      valued = %w[--name --add-dir --settings --model --agent --permission-mode --allowed-tools]
      args = ARGV - ['--bg']
      flags = []
      until args.empty?
        arg = args.shift
        if arg == '--resume'
          args.shift
        elsif arg.start_with?('--')
          flags << arg
          flags << args.shift if valued.include?(arg)
        end
      end
      name = ARGV.each_cons(2).to_h['--name'].to_s
      cwd = Dir.pwd
      job = File.join(home, '.claude', 'jobs', '1a2b3c4d')
      dir = File.join(home, '.claude', 'projects', cwd.tr('/.', '--'))
      FileUtils.mkdir_p([job, dir])
      state = { name: name, sessionId: '#{SESSION}', cwd: cwd, state: 'working', respawnFlags: flags, originCwd: cwd, linkScanPath: File.join(dir, "#{SESSION}.jsonl") }
      File.write(File.join(job, 'state.json'), JSON.generate(state))
      row = { id: '1a2b3c4d', name: name, state: 'idle', status: 'idle', sessionId: '#{SESSION}', cwd: cwd }
      %w[live.json all.json].each do |file|
        path = File.join('#{@bin}', file)
        rows = JSON.parse(File.read(path)).reject { |job| job['id'] == '1a2b3c4d' }
        File.write(path, JSON.generate(rows << row))
      end
      FileUtils.touch(File.join(dir, '#{SESSION}.jsonl'))
      File.open(File.join(home, '.claude', 'launches'), 'a') { |f| f.puts ARGV.join(' ') }
      sessions = File.join(home, ".claude", "sessions")
      FileUtils.mkdir_p(sessions)
      File.write(File.join(sessions, "4242.json"), JSON.generate(sessionId: "#{SESSION}", name: name, cwd: cwd))
      puts 'backgrounded · 1a2b3c4d · ' + name
    RUBY
  end
end
