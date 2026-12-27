require_relative '../../spec_helper'
require 'dude/launch/yolo_shell'

describe Dude::Launch::YoloShell do
  include RR::DSL

  let(:line) { 'claude --dangerously-skip-permissions -c "go on"' }
  let(:direct) { ['claude', '--dangerously-skip-permissions', '-c', 'go on'] }
  let(:zsh_argv) { ['zsh', '-c', "source ~/.zshrc; #{line}"] }
  let(:fixtures) { File.expand_path('../../fixtures/yolo_shell', __dir__) }
  let(:bin) { "#{fixtures}/bin" }
  let(:env) { { 'SHELL' => "#{bin}/zsh", 'PATH' => bin } }
  let(:argv) { described_class.new(env).argv(line) }

  context 'when SHELL is zsh' do
    it('sources the zshrc in zsh, the same call as before') do
      expect(argv).to eq ['zsh', '-c', "source ~/.zshrc; #{line}"]
    end

    it('calls zsh by its name') do
      expect(argv.first).to eq 'zsh'
    end
  end

  context 'when SHELL is bash' do
    let(:env) { { 'SHELL' => "#{bin}/bash", 'PATH' => bin } }

    it('sources the bashrc in bash') do
      expect(argv).to eq ['bash', '-c', "source ~/.bashrc; #{line}"]
    end
  end

  context 'when SHELL is fish' do
    let(:env) { { 'SHELL' => "#{bin}/fish", 'PATH' => bin } }

    it('starts claude directly in fish') do
      expect(argv).to eq direct
    end
  end

  context 'when SHELL is not on the machine' do
    let(:env) { { 'SHELL' => '/nonexistent/dude/zsh', 'PATH' => bin } }

    it('starts claude directly when SHELL is not on the machine') do
      expect(argv).to eq direct
    end
  end

  context 'when SHELL is a folder, not a file' do
    let(:env) { { 'SHELL' => "#{fixtures}/folder/zsh", 'PATH' => bin } }

    it('starts claude directly when SHELL is a folder, not a file') do
      expect(argv).to eq direct
    end
  end

  context 'when SHELL is not executable' do
    let(:env) { { 'SHELL' => "#{fixtures}/plain/zsh", 'PATH' => bin } }

    it('starts claude directly when SHELL is not executable') do
      expect(argv).to eq direct
    end
  end

  context 'when zsh on PATH is not executable' do
    let(:plain) { "#{fixtures}/plain" }
    let(:env) { { 'SHELL' => "#{plain}/zsh", 'PATH' => plain } }

    it('starts claude directly when zsh on PATH is not executable') do
      expect(argv).to eq direct
    end
  end

  context 'when SHELL is zsh but zsh on PATH is not executable' do
    let(:env) { { 'SHELL' => "#{bin}/zsh", 'PATH' => "#{fixtures}/plain" } }

    it('starts claude directly when zsh on PATH is not executable') do
      expect(argv).to eq direct
    end
  end

  context 'when SHELL is empty' do
    let(:env) { { 'SHELL' => '', 'PATH' => bin } }

    it('starts claude directly when SHELL is empty') do
      expect(argv).to eq direct
    end
  end

  context 'when SHELL is not set' do
    let(:env) { { 'PATH' => bin } }

    it('starts claude directly when SHELL is not set') do
      expect(argv).to eq direct
    end
  end

  context 'when PATH is not set' do
    let(:env) { { 'SHELL' => "#{bin}/zsh" } }

    it('starts claude directly when PATH is not set') do
      expect(argv).to eq direct
    end
  end

  context 'when zsh is not in PATH' do
    let(:env) { { 'SHELL' => "#{bin}/zsh", 'PATH' => '/nonexistent/dude' } }

    it('starts claude directly when zsh is not in PATH') do
      expect(argv).to eq direct
    end
  end

  context 'when zsh is in the second entry of PATH' do
    let(:path) { "/nonexistent/dude:#{bin}" }
    let(:env) { { 'SHELL' => "#{bin}/zsh", 'PATH' => path } }

    it('sources the zshrc when zsh is in the second entry of PATH') do
      expect(argv).to eq ['zsh', '-c', "source ~/.zshrc; #{line}"]
    end
  end

  context 'when the env is the default ENV' do
    before do
      stub(ENV)['SHELL'] { "#{bin}/zsh" }
      stub(ENV).fetch('PATH', '') { bin }
    end

    it('takes ENV by default, with no change to ENV') do
      expect(described_class.new.argv(line)).to eq zsh_argv
    end
  end
end
