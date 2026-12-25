module AzorStub
  def azor_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'

      abort 'usage: azor NAME TEXT' unless ARGV.size == 2
      name, text = ARGV
      id = text[/\\Arun CronDelete with id (\\S+)\\z/, 1]
      if id
        states = Dir.glob('#{@home}/.claude/jobs/*/state.json')
        state = states.find { |path| JSON.parse(File.read(path))['name'] == name }
        abort "no dude named \#{name}" unless state

        call = { type: 'tool_use', name: 'CronDelete', input: { id: id } }
        line = JSON.generate(message: { content: [call] })
        path = File.join(File.dirname(state), 'parent-transcript.jsonl')
        File.write(path, "\#{line}\\n", mode: 'a')
      else
        rows = JSON.parse(File.read('#{@bin}/live.json'))
        if rows.any? { |row| row['name'] == name && row['stuck'] }
          puts "no answer from \#{name}"
          exit 1
        end
        File.write('#{@bin}/azor.log', "\#{name}\\t\#{text}\\n", mode: 'a')
      end
    RUBY
  end
end
