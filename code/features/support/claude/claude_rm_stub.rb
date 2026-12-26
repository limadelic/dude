module ClaudeRmStub
  def rm_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'
      require 'fileutils'
      require 'tmpdir'

      id = ARGV[1]
      job = File.join(ENV.fetch('HOME'), '.claude', 'jobs', id)
      Dir.mktmpdir('gone', '#{@bin}') { |gone| FileUtils.mv(job, gone) } if File.directory?(job)
      %w[live.json all.json].each do |file|
        path = File.join('#{@bin}', file)
        rows = JSON.parse(File.read(path))
        File.write(path, JSON.generate(rows.reject { |row| row.values_at('id', 'sessionId').include?(id) }))
      end
    RUBY
  end
end
