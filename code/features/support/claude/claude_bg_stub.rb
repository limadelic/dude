module ClaudeBgStub
  SESSIONS = %w[
    1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d
    2b3c4d5e-6f7a-4b8c-9d0e-1f2a3b4c5d6e
    3c4d5e6f-7a8b-4c9d-8e0f-2a3b4c5d6e7f
  ]

  def silent_stub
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
      resume = nil
      until args.empty?
        arg = args.shift
        if arg == '--resume'
          resume = args.shift
        elsif arg.start_with?('--')
          flags << arg
          flags << args.shift if valued.include?(arg)
        end
      end
      free = #{SESSIONS.inspect}.find { |s| !File.directory?(File.join(home, '.claude', 'jobs', s[0, 8])) }
      sid = (resume unless flags.include?('--fork-session')) || free || abort('no id left for a new dude')
      id = sid[0, 8]
      name = ARGV.each_cons(2).to_h['--name'].to_s
      cwd = Dir.pwd
      File.write(File.join('#{@bin}', 'launch_dirs'), "\#{ARGV.join(' ')} in \#{cwd}\\n", mode: 'a')
      job = File.join(home, '.claude', 'jobs', id)
      dir = File.join(home, '.claude', 'projects', cwd.tr('/.', '--'))
      FileUtils.mkdir_p([job, dir])
      state = { name: name, sessionId: sid, cwd: cwd, state: 'working', respawnFlags: flags }
      File.write(File.join(job, 'state.json'), JSON.generate(state))
      row = { id: id, name: name, state: 'idle', status: 'idle', pid: Process.pid, sessionId: sid, cwd: cwd }
      %w[live.json all.json].each do |file|
        path = File.join('#{@bin}', file)
        rows = JSON.parse(File.read(path)).reject { |job| job['sessionId'] == sid }
        File.write(path, JSON.generate(rows << row))
      end
      FileUtils.touch(File.join(dir, "\#{sid}.jsonl"))
      File.open(File.join(home, '.claude', 'launches'), 'a') { |f| f.puts ARGV.join(' ') }
      puts 'backgrounded · ' + id + ' · ' + name
    RUBY
  end
end
