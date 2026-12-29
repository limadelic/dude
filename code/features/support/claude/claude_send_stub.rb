module ClaudeSendStub
  def send_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      require 'json'

      args = ARGV
      text = args.last[%r{\\A<words>(.*)</words>\\z}m, 1]
      prompt = args[args.index('--system-prompt') + 1]
      name = prompt[/named (.+?) with/, 1]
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
      end
      ok = !File.exist?('#{@bin}/unsent')
      input = { to: name, summary: 'words', message: text }
      call = { type: 'tool_use', id: 'call1', name: 'SendMessage', input: input }
      back = { type: 'tool_result', tool_use_id: 'call1' }
      back[:content] = [{ type: 'text', text: JSON.generate(success: ok) }]
      init = { type: 'system', subtype: 'init', permissionMode: 'default' }
      puts JSON.generate(init)
      puts JSON.generate(type: 'assistant', message: { content: [call] })
      puts JSON.generate(type: 'user', message: { content: [back] })
    RUBY
  end
end
