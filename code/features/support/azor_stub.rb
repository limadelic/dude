module AzorStub
  def azor_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'

      name, text = ARGV
      id = text[/\\Arun CronDelete with id (\\S+)\\z/, 1] or abort text
      states = Dir.glob('#{@home}/.claude/jobs/*/state.json')
      state = states.find { |path| JSON.parse(File.read(path))['name'] == name }
      abort "no silo named \#{name}" unless state

      call = { type: 'tool_use', name: 'CronDelete', input: { id: id } }
      line = JSON.generate(message: { content: [call] })
      path = File.join(File.dirname(state), 'parent-transcript.jsonl')
      File.write(path, "\#{line}\\n", mode: 'a')
    RUBY
  end
end
