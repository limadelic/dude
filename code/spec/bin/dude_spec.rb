require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative 'child_env'

describe 'bin/dude' do
  include ChildEnv

  let(:bin) { File.expand_path('../../bin/dude', __dir__) }

  it 'prints a refusal on stderr and exits 1' do
    allow(Dude::Helpers::Cli).to receive(:start) do
      raise Dude::Refusal, 'that means more than one dude: name one'
    end

    expect do
      expect { load bin }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq(1)
      end
    end.to output("failed: that means more than one dude: name one\n").to_stderr
  end

  it 'prints the refusal when warnings are off' do
    allow(Dude::Helpers::Cli).to receive(:start) do
      raise Dude::Refusal, 'that means more than one dude: name one'
    end
    verbose = $VERBOSE
    $VERBOSE = nil

    expect do
      expect { load bin }.to raise_error(SystemExit)
    end.to output("failed: that means more than one dude: name one\n").to_stderr
  ensure
    $VERBOSE = verbose
  end

  describe 'a message under LC_ALL=C' do
    let(:name) { 'walter ⑂ fix' }
    let(:home) { Dir.mktmpdir('bin_home') }
    let(:fake) { Dir.mktmpdir('bin_claude') }
    let(:env) do
      {
        'HOME' => home,
        'LC_ALL' => 'C',
        'PATH' => "#{fake}:/usr/bin:/bin"
      }.merge(bundler_off, 'RUBYLIB' => eli_lib)
    end

    def line(data)
      JSON.generate(data)
    end

    def reply
      use = {
        type: 'assistant',
        message: { content: [call] }
      }
      back = {
        type: 'user',
        message: { content: [result] }
      }
      [line(use), line(back)]
    end

    def call
      {
        type: 'tool_use',
        id: 'c1',
        name: 'SendMessage',
        input: { to: name, message: 'hello', summary: 'x' }
      }
    end

    def result
      {
        type: 'tool_result',
        tool_use_id: 'c1',
        is_error: false,
        content: [{ type: 'text', text: line(success: true) }]
      }
    end

    def script(rows, sender)
      "#!/bin/sh\nif [ \"$1\" = agents ]; then\ncat <<'EOF'\n#{rows}\nEOF\n" \
        "exit 0\nfi\ncat <<'EOF'\n#{sender.join("\n")}\nEOF\n"
    end

    def fake_claude
      rows = line([{ name: name, id: 'abcd1234', state: 'running', pid: 4242 }])
      sender = [line(type: 'system', permissionMode: 'default')] + reply
      path = File.join(fake, 'claude')
      File.write(path, script(rows, sender))
      File.chmod(0o755, path)
    end

    def job
      dir = File.join(home, '.claude', 'jobs', 'abcd1234')
      FileUtils.mkdir_p(dir)
      state = line(respawnFlags: ['--dangerously-skip-permissions'])
      File.write(File.join(dir, 'state.json'), state)
    end

    it 'holds the text for a dude with the skip flag and no sender prompts' do
      job
      fake_claude
      out, err, status = Open3.capture3(env, RbConfig.ruby, bin, name, 'hello')
      expect(out).to eq("“hello” → held by #{name}\n")
      expect(err).to eq('')
      expect(status.exitstatus).to eq(0)
    end
  end

  describe 'a run cut short while the files load' do
    let(:home) { Dir.mktmpdir('bin_home') }
    let(:folder) { Dir.mktmpdir('bin_thor') }
    let(:env) do
      {
        'HOME' => home,
        'PATH' => ENV.fetch('PATH')
      }.merge(bundler_off, 'RUBYLIB' => eli_lib)
    end

    after do
      FileUtils.rm_rf(home)
      FileUtils.rm_rf(folder)
    end

    def run_with(thor)
      File.write(File.join(folder, 'thor.rb'), thor)
      Open3.capture3(env, RbConfig.ruby, '-I', folder, bin, 'version')
    end

    it 'exits 130 with no output on Ctrl-C' do
      out, err, status = run_with(
        "Process.kill('INT', Process.pid)\nsleep 1\n"
      )
      expect(out).to eq('')
      expect(err).to eq('')
      expect(status.exitstatus).to eq(130)
    end

    it 'names the LoadError and no NameError' do
      _out, err, _status = run_with("raise LoadError, 'x'\n")
      expect(err).to include('x (LoadError)')
      expect(err).not_to include('NameError')
    end
  end
end
