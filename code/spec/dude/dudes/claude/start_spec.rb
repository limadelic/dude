require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

module Dude
  module Dudes
    class Claude
      describe Start do
        let(:call) { Object.new }
        let(:ask) { Object.new }
        let(:question) { Object.new }
        let(:folder) { '/fixture/dom/fig' }
        let(:arguments) { ['--bg', '--name', 'robin'] }
        let(:refusal) { 'Workspace not trusted. Run `claude` once.' }
        let(:failed) { Failed }
        let(:failure) { failed.new(refusal, all: "starting\n#{refusal}\n") }
        let(:reply) { raise failure }
        let(:terminal) { true }
        let(:sut) { described_class.new(call, ask) }
        let(:result) { sut.run(*arguments, chdir: folder) }

        before do
          stub(call).run(*arguments, chdir: folder) { reply }
          stub(ask).terminal? { terminal }
          stub(ask).new(arguments, folder, refusal) { question }
          stub(question).call { 'backgrounded · 2b3c4d5e' }
        end

        context 'when claude runs' do
          let(:reply) { "backgrounded · 1a2b3c4d · robin\n" }

          it('returns the output') { expect(result).to eq reply }

          context 'when the output quotes the refusal' do
            let(:reply) { "#{refusal}\n" }

            it('asks nothing') { expect(result).to eq reply }
          end
        end

        context 'when claude refuses the folder' do
          it 'asks on the terminal and returns the job it made' do
            expect(result).to eq 'backgrounded · 2b3c4d5e'
          end

          context 'when there is no terminal' do
            let(:terminal) { false }

            it 'raises the refusal' do
              expect { result }.to raise_error(failed, refusal)
            end
          end
        end

        context 'when claude asks for the disclaimer' do
          let(:disclaimer) do
            '--bg with bypassPermissions requires accepting the disclaimer ' \
            'first. Run `claude --dangerously-skip-permissions` ' \
            'once interactively.'
          end
          let(:yolo) { 'run `dude yolo` first' }
          let(:failure) { failed.new(disclaimer, all: "#{disclaimer}\n") }

          it 'raises the yolo hint without asking' do
            expect { result }.to raise_error(failed, yolo)
          end
        end

        context 'when claude fails for another reason on a terminal' do
          let(:failure) { failed.new('no room') }

          it 'raises it without asking' do
            expect { result }.to raise_error(failed, 'no room')
          end
        end
      end
    end
  end
end
