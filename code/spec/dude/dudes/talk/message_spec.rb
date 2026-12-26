require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/message'

describe Dude::Dudes::Talk::Message do
  let(:text) { 'run CronDelete with id c0ffee42' }
  let(:sut) { described_class.new('wren', text) }
  let(:bin) { Dir.mktmpdir('message_bin') }
  let(:reply) { sent_line }
  let(:sent_line) { send_lines }

  def send_lines(name: 'wren', msg: text, ok: true, calls: 1, content: nil,
    error: false)
    use = {
      type: 'tool_use', id: 'c1', name: 'SendMessage',
      input: { to: name, message: msg, summary: 'x' }
    }
    back = {
      type: 'tool_result', tool_use_id: 'c1', is_error: error,
      content: content || [{ type: 'text', text: JSON.generate(success: ok) }]
    }
    [JSON.generate(type: 'assistant', message: { content: [use] * calls })] +
      [JSON.generate(type: 'user', message: { content: [back] })]
  end

  def fake_claude(lines, exit_code: 0, err: [], agents: nil)
    path = File.join(bin, 'claude')
    File.write(
      path,
      "#!/bin/sh\n#{agents_case(agents)}cat <<'EOF'\n" \
      "#{lines.join("\n")}\nEOF\n#{stderr(err)}exit #{exit_code}\n"
    )
    File.chmod(0o755, path)
  end

  def agents_case(agents)
    return '' unless agents

    "if [ \"$1\" = agents ]; then\ncat <<'EOF'\n#{agents}\nEOF\nexit 0\nfi\n"
  end

  def row(state: 'running')
    JSON.generate([{ name: 'wren', id: 'abcd1234', state: state, pid: 4242 }])
  end

  def job(flags)
    dir = File.join(ENV['HOME'], '.claude', 'jobs', 'abcd1234')
    FileUtils.mkdir_p(dir)
    File.write(
      File.join(dir, 'state.json'),
      JSON.generate(respawnFlags: flags)
    )
  end

  def sender(mode)
    [JSON.generate(type: 'system', permissionMode: mode)] + reply
  end

  def stderr(err)
    return '' if err.empty?

    "cat <<'EOF' >&2\n#{err.join("\n")}\nEOF\n"
  end

  around do |example|
    old = [ENV['PATH'], ENV['HOME']]
    ENV['PATH'] = "#{bin}:#{RbConfig::CONFIG['bindir']}:/usr/bin:/bin"
    ENV['HOME'] = Dir.mktmpdir('message_home')
    example.run
  ensure
    ENV['PATH'], ENV['HOME'] = old
  end

  describe 'call' do
    it 'sends the text when the reply proves it' do
      fake_claude(reply)
      expect(sut.call).to eq(:sent)
    end

    it 'sends when the live rows cannot be read after the send' do
      fake_claude(reply, agents: 'not json')
      expect(sut.call).to eq(:sent)
    end

    it 'sends when no live row exists' do
      fake_claude(sender('default'), agents: '[]')
      expect(sut.call).to eq(:sent)
    end

    it 'holds the text when the live job of the name is held' do
      job(['--dangerously-skip-permissions'])
      fake_claude(sender('default'), agents: row)
      expect(sut.call).to eq(:held)
    end

    it 'sends when two live rows have the name, in both orders' do
      job(['--dangerously-skip-permissions'])
      twins = [
        { name: 'wren', id: 'abcd1234', state: 'running' },
        { name: 'wren', id: 'ef567890', state: 'running' }
      ]
      fake_claude(sender('default'), agents: JSON.generate(twins))
      expect(sut.call).to eq(:sent)
      fake_claude(sender('default'), agents: JSON.generate(twins.reverse))
      expect(sut.call).to eq(:sent)
    end

    it 'sends when the job has no bypass flag' do
      job([])
      fake_claude(sender('default'), agents: row)
      expect(sut.call).to eq(:sent)
    end

    it 'hands the text after -- as one argument' do
      fake_claude(reply)
      expect(sut.arguments.last(2)).to eq(['--', text])
    end

    it 'hands a hard text to claude as one argument' do
      hard = "-x \"q\" 'q' $HOME `id`\nnew 🎳"
      expect(described_class.new('wren', hard).arguments.last(2))
        .to eq(['--', hard])
    end

    it 'sends SendMessage only, with no permission or bare flag' do
      flags = sut.arguments
      expect(flags).to include('--tools', 'SendMessage', '--strict-mcp-config')
      expect(flags).not_to include('--allowedTools', '--bare')
      expect(flags.join(' ')).not_to include('permission', 'dangerously')
    end

    it 'fails when haiku changed the text' do
      fake_claude(send_lines(msg: 'other'))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails when there is no call' do
      fake_claude(send_lines(calls: 0))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails on two calls' do
      fake_claude(send_lines(calls: 2))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails when the target is wrong' do
      fake_claude(send_lines(name: 'other'))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails when the result is not a success' do
      fake_claude(send_lines(ok: false))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails on a broken line of JSON' do
      fake_claude(['{not json'])
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'raises the last line when claude fails' do
      fake_claude(['no login'], exit_code: 1)
      expect {
        sut.call
      }.to raise_error(Dude::Dudes::Claude::Failed, 'no login')
    end

    it 'raises the result of a JSON line, never the raw JSON' do
      line = JSON.generate(type: 'result', result: "Not logged in\nrun login")
      fake_claude([line], exit_code: 1)
      expect {
        sut.call
      }.to raise_error(Dude::Dudes::Claude::Failed, 'Not logged in')
    end

    it 'raises the first line with text of a result that starts blank' do
      line = JSON.generate(type: 'result', result: "\nNot logged in\nrun login")
      fake_claude([line], exit_code: 1)
      expect {
        sut.call
      }.to raise_error(Dude::Dudes::Claude::Failed, 'Not logged in')
    end

    it 'says the words did not arrive when the JSON has no result' do
      line = JSON.generate(type: 'result', subtype: 'error_during_execution')
      fake_claude([line], exit_code: 1)
      expect {
        sut.call
      }.to raise_error(Dude::Dudes::Claude::Failed, 'the words did not arrive')
    end

    it 'says the words did not arrive for a broken half of JSON' do
      fake_claude(['{"type":"result","resu'], exit_code: 1)
      expect {
        sut.call
      }.to raise_error(Dude::Dudes::Claude::Failed, 'the words did not arrive')
    end

    it 'raises missing when claude is not on the PATH' do
      ENV['PATH'] = bin
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
    end

    it 'fails when the result is no success' do
      named = described_class.new('nobody', text)
      fake_claude(send_lines(name: 'nobody', ok: false))
      expect { named.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails when the call goes to another name' do
      named = described_class.new('nobody', text)
      fake_claude(send_lines(name: 'wren'))
      expect { named.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'reads a tool result whose content is a plain string' do
      fake_claude(send_lines(content: JSON.generate(success: true)))
      expect { sut.call }.not_to raise_error
    end

    it 'finds the success in any text part' do
      parts = [
        { type: 'text', text: 'done' },
        { type: 'text', text: JSON.generate(success: true) }
      ]
      fake_claude(send_lines(content: parts))
      expect { sut.call }.not_to raise_error
    end

    it 'fails a refusal that quotes success true in its text' do
      refusal = JSON.generate(success: false, detail: { success: true })
      fake_claude(send_lines(content: refusal))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails a refusal in a text part that quotes success true' do
      refusal = JSON.generate(success: false, detail: { success: true })
      fake_claude(send_lines(content: [{ type: 'text', text: refusal }]))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails a text part that is prose with success true in it' do
      prose = 'the user wrote "success":true'
      fake_claude(send_lines(content: [{ type: 'text', text: prose }]))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails a result marked is_error, even with a success text' do
      fake_claude(send_lines(error: true))
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'sends when the output has a blank line' do
      fake_claude(['', *reply, ''])
      expect(sut.call).to eq(:sent)
    end

    it 'sends when a warning goes to stderr' do
      fake_claude(reply, err: ['warning: slow start'])
      expect(sut.call).to eq(:sent)
    end

    it 'fails when no line is JSON' do
      fake_claude(['warning only'])
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails on empty output' do
      fake_claude([])
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails a right call with no result' do
      use = {
        type: 'tool_use', id: 'c1', name: 'SendMessage',
        input: { to: 'wren', message: text, summary: 'x' }
      }
      fake_claude(
        [
          JSON.generate(
            type: 'assistant',
            message: { content: [use] }
          )
        ]
      )
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end

    it 'fails when claude exits 1 after a success' do
      fake_claude(reply, exit_code: 1)
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end
  end
end
