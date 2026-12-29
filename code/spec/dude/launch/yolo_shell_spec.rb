require_relative '../../spec_helper'
require 'dude/launch/yolo_shell'

module Dude
  module Launch
    describe YoloShell do
      let(:line) { 'claude --dangerously-skip-permissions -c "go on"' }
      let(:direct) do
        ['claude', '--dangerously-skip-permissions', '-c', 'go on']
      end
      let(:fixtures) { File.expand_path('../../fixtures/yolo_shell', __dir__) }
      let(:bin) { "#{fixtures}/bin" }
      let(:vars) { { 'SHELL' => "#{bin}/zsh", 'PATH' => bin } }
      let(:argv) { described_class.new.argv(line) }

      before do
        stub(Env)['SHELL'] { vars['SHELL'] }
        stub(Env).fetch('PATH', '') { vars.fetch('PATH', '') }
      end

      context 'when SHELL is zsh' do
        it('sources the zshrc in zsh') do
          expect(argv).to eq ['zsh', '-c', "source ~/.zshrc; #{line}"]
        end

        it('calls zsh by its name') do
          expect(argv.first).to eq 'zsh'
        end
      end

      context 'when SHELL is bash' do
        let(:vars) { { 'SHELL' => "#{bin}/bash", 'PATH' => bin } }

        it('sources the bashrc in bash') do
          expect(argv).to eq ['bash', '-c', "source ~/.bashrc; #{line}"]
        end
      end

      context 'when SHELL is fish' do
        let(:vars) { { 'SHELL' => "#{bin}/fish", 'PATH' => bin } }

        it('starts claude directly in fish') do
          expect(argv).to eq direct
        end
      end

      context 'when SHELL is not on the machine' do
        let(:vars) { { 'SHELL' => '/nonexistent/dude/zsh', 'PATH' => bin } }

        it('starts claude directly when SHELL is not on the machine') do
          expect(argv).to eq direct
        end
      end

      context 'when SHELL is a folder, not a file' do
        let(:vars) { { 'SHELL' => "#{fixtures}/folder/zsh", 'PATH' => bin } }

        it('starts claude directly when SHELL is a folder, not a file') do
          expect(argv).to eq direct
        end
      end

      context 'when SHELL is not executable' do
        let(:vars) { { 'SHELL' => "#{fixtures}/plain/zsh", 'PATH' => bin } }

        it('starts claude directly when SHELL is not executable') do
          expect(argv).to eq direct
        end
      end

      context 'when SHELL is zsh but zsh on PATH is not executable' do
        let(:vars) do
          { 'SHELL' => "#{bin}/zsh", 'PATH' => "#{fixtures}/plain" }
        end

        it('starts claude directly when zsh on PATH is not executable') do
          expect(argv).to eq direct
        end
      end

      context 'when SHELL is empty' do
        let(:vars) { { 'SHELL' => '', 'PATH' => bin } }

        it('starts claude directly when SHELL is empty') do
          expect(argv).to eq direct
        end
      end

      context 'when SHELL is not set' do
        let(:vars) { { 'PATH' => bin } }

        it('starts claude directly when SHELL is not set') do
          expect(argv).to eq direct
        end
      end

      context 'when PATH is not set' do
        let(:vars) { { 'SHELL' => "#{bin}/zsh" } }

        it('starts claude directly when PATH is not set') do
          expect(argv).to eq direct
        end
      end

      context 'when zsh is not in PATH' do
        let(:vars) do
          { 'SHELL' => "#{bin}/zsh", 'PATH' => '/nonexistent/dude' }
        end

        it('starts claude directly when zsh is not in PATH') do
          expect(argv).to eq direct
        end
      end

      context 'when zsh is in the second entry of PATH' do
        let(:path) { "/nonexistent/dude:#{bin}" }
        let(:vars) { { 'SHELL' => "#{bin}/zsh", 'PATH' => path } }

        it('sources the zshrc when zsh is in the second entry of PATH') do
          expect(argv).to eq ['zsh', '-c', "source ~/.zshrc; #{line}"]
        end
      end
    end
  end
end
