module ClaudeRespawnStub
  def respawn_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'
      require 'fileutils'

      id = ARGV[1]
      rows = JSON.parse(File.read('#{File.join(@bin, 'all.json')}'))
      row = rows.find { |job| job.values_at('id', 'sessionId').include?(id) }
      abort "No job matching '\#{id}'" unless row
      path = '#{File.join(@bin, 'live.json')}'
      live = JSON.parse(File.read(path))
      live << row unless live.any? { |job| job['id'] == row['id'] }
      File.write(path, JSON.generate(live))
      sessions = File.join(ENV.fetch('HOME'), '.claude', 'sessions')
      FileUtils.mkdir_p(sessions)
      session = { sessionId: row['sessionId'], name: row['name'], cwd: Dir.pwd }
      File.write(File.join(sessions, "\#{row['id']}.json"), JSON.generate(session))
      puts "respawned \#{id}"
    RUBY
  end
end
