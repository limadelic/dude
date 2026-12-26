module ClaudeStopStub
  def stop_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'

      id = ARGV[1]
      path = '#{File.join(@bin, 'live.json')}'
      rows = JSON.parse(File.read(path))
      row = rows.find { |live| live.values_at('id', 'sessionId').include?(id) }
      abort "No job matching '\#{id}'" unless row
      abort "Could not stop \#{row['name']}" if row['stuck']

      File.write(path, JSON.generate(rows - [row]))
      puts "stopped \#{row['id']}"
    RUBY
  end
end
