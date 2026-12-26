module ClaudeRespawnStub
  def respawn_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'

      id = ARGV[1]
      rows = JSON.parse(File.read('#{File.join(@bin, 'all.json')}'))
      row = rows.find { |job| job.values_at('id', 'sessionId').include?(id) }
      abort "No job matching '\#{id}'" unless row
      path = '#{File.join(@bin, 'live.json')}'
      live = JSON.parse(File.read(path)).reject { |job| job['id'] == row['id'] }
      live << row.merge('pid' => Process.pid)
      File.write(path, JSON.generate(live))
      puts "respawned \#{id}"
    RUBY
  end
end
