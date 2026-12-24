module ClaudeRmStub
  def rm_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'

      id = ARGV[1]
      %w[live.json all.json].each do |file|
        path = File.join('#{@bin}', file)
        rows = JSON.parse(File.read(path))
        File.write(path, JSON.generate(rows.reject { |row| row.values_at('id', 'sessionId').include?(id) }))
      end
    RUBY
  end
end
