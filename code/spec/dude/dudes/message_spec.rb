require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/message'

describe Dude::Dudes::Message do
  let(:text) { 'run CronDelete with id c0ffee42' }
  let(:sut) { described_class.new('wren', text) }
  let(:bin) { Dir.mktmpdir('message_bin') }
  let(:reply) { sent_line }
  let(:sent_line) { send_lines }

  def send_lines(name: 'wren', msg: text, ok: true, calls: 1)
    use = {
      type: 'tool_use', id: 'c1', name: 'SendMessage',
      input: { to: name, message: msg, summary: 'x' }
    }
    back = {
      type: 'tool_result', tool_use_id: 'c1',
      content: [{ type: 'text', text: JSON.generate(success: ok) }]
    }
    [JSON.generate(type: 'assistant', message: { content: [use] * calls })] +
      [JSON.generate(type: 'user', message: { content: [back] })]
  end

  def fake_claude(lines, exit_code: 0)
    path = File.join(bin, 'claude')
    File.write(
      path,
      "#!/bin/sh\ncat <<'EOF'\n#{lines.join("\n")}\nEOF\nexit #{exit_code}\n"
    )
    File.chmod(0o755, path)
  end

  around do |example|
    old = ENV['PATH']
    ENV['PATH'] = "#{bin}:#{RbConfig::CONFIG['bindir']}:/usr/bin:/bin"
    example.run
  ensure
    ENV['PATH'] = old
  end

  describe 'call' do
    it 'sends the text when the reply proves it' do
      fake_claude(reply)
      expect { sut.call }.not_to raise_error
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

    it 'raises missing when claude is not on the PATH' do
      ENV['PATH'] = bin
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
    end

    it 'fails a name nobody has (not proved with the real claude)' do
      named = described_class.new('nobody', text)
      fake_claude(send_lines(name: 'nobody', ok: false))
      expect { named.call }.to raise_error(Dude::Dudes::Claude::Failed)
    end
  end
end
