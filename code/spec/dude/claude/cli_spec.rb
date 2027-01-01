require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/cli'

module Dude
  module Claude
    describe Cli do
      let(:folder) { '/fixture/dom/fig' }
      let(:unset) do
        { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
      end
      let(:status) { Object.new }
      let(:ok) { true }
      let(:exists) { true }
      let(:out) { "stopped 1a2b3c4d\n" }
      let(:err) { '' }
      let(:spawned) { [out, err, status] }
      let(:arguments) { ['--bg', '--name', 'robin'] }
      let(:refusal) { 'Workspace not trusted. Run `claude` once.' }
      let(:disclaimer) do
        '--bg with bypassPermissions requires accepting the disclaimer ' \
          'first. Run `claude --dangerously-skip-permissions` ' \
          'once interactively.'
      end
      let(:terminal) { true }
      let(:question) { Object.new }
      let(:job) { 'backgrounded · 2b3c4d5e' }
      let(:gone) { raise_error(Failure::Failed, "no folder #{folder}") }
      let(:missing) { raise_error(Failure::Missing) }
      let(:no_room) { raise_error(Failure::Failed, 'no room') }
      let(:slow) { raise_error(Failure::Failed, 'warning: slow start') }
      let(:full) { raise_error(Failure::Failed, 'full ⑂') }
      let(:refuse) { raise_error(Failure::Failed, refusal) }
      let(:yolo) { raise_error(Failure::Failed, 'run `dude yolo` first') }

      before do
        stub(Files).directory?(folder) { exists }
        stub(status).success? { ok }
      end

      describe '.run' do
        let(:command) { [unset, 'claude', 'stop', '1a2b3c4d'] }
        let(:result) { described_class.run('stop', '1a2b3c4d', chdir: folder) }
        let(:error) do
          result
        rescue Failure::Failed => e
          e
        end

        before { stub(Shell).capture3(*command, chdir: folder) { spawned } }

        it('runs claude with no model') { expect(result).to eq out }

        context 'when no folder is given' do
          let(:folder) { '.' }
          let(:result) { described_class.run('stop', '1a2b3c4d') }

          it('runs claude in the current folder') { expect(result).to eq out }
        end

        context 'when the folder is empty' do
          let(:folder) { nil }
          let(:exists) { false }

          it('checks no folder') { expect(result).to eq out }
        end

        context 'when the output is US-ASCII' do
          let(:out) { "stopped 1a2b3c4d\n".dup.force_encoding('US-ASCII') }
          let(:coding) { result.encoding }

          it('returns UTF-8') { expect(coding).to eq Encoding.find('UTF-8') }
        end

        context 'when claude succeeds with a warning on stderr' do
          let(:err) { "warning: slow start\n" }

          it('returns stdout despite a warning') { expect(result).to eq out }
        end

        context 'when the folder does not exist' do
          let(:exists) { false }

          before { dont_allow(Shell).capture3 }

          it('raises Failed for a gone folder') { expect { result }.to gone }
        end

        context 'when claude is not on the PATH' do
          let(:spawned) { nil }

          it('raises Missing') { expect { result }.to missing }
        end

        context 'when claude fails' do
          let(:ok) { false }
          let(:out) { "starting\nno room\n" }

          it('raises the last line printed') { expect { result }.to no_room }
          it('raises Failed with all output') { expect(error.all).to eq out }

          context 'when the message has spaces around it' do
            let(:out) { '' }
            let(:err) { "  no room  \n" }

            it('trims spaces') { expect { result }.to no_room }
          end

          context 'when the output ends with empty lines' do
            let(:out) { "starting\nno room\n\n" }

            it('raises the last line not empty') do
              expect { result }.to no_room
            end
          end

          context 'when the message is on stderr' do
            let(:out) { "Workspace not trusted.\n" }
            let(:err) { "starting\nwarning: slow start\n" }

            it('raises the last line of stderr') { expect { result }.to slow }
            it('keeps both streams') { expect(error.all).to eq out + err }
          end

          context 'when stderr has a non-ASCII character' do
            let(:out) { '' }
            let(:err) { "starting\nfull ⑂\n".dup.force_encoding('US-ASCII') }

            it('raises the line as UTF-8') { expect { result }.to full }
          end
        end
      end

      describe '.start' do
        let(:ok) { false }
        let(:out) { "#{refusal}\n" }
        let(:command) { [unset, 'claude', *arguments] }
        let(:result) { described_class.start(*arguments, chdir: folder) }

        before do
          stub(Shell).capture3(*command, chdir: folder) { spawned }
          stub(Trust).terminal? { terminal }
          stub(Trust).new(unset, arguments, folder, refusal) { question }
          stub(question).call { job }
        end

        context 'when claude runs' do
          let(:ok) { true }
          let(:out) { "backgrounded · 1a2b3c4d · robin\n" }

          it('returns the output') { expect(result).to eq out }

          context 'when the output quotes the refusal' do
            let(:out) { "#{refusal}\n" }

            it('asks nothing') { expect(result).to eq out }
          end
        end

        context 'when claude refuses the folder' do
          it('asks and returns the job') { expect(result).to eq job }

          context 'when there is no terminal' do
            let(:terminal) { false }

            it('raises the refusal') { expect { result }.to refuse }
          end
        end

        context 'when the refusal is on stdout and a warning on stderr' do
          let(:folder) { '/fig' }
          let(:refusal) { 'warning: slow start' }
          let(:out) { "Workspace not trusted.\n" }
          let(:err) { "warning: slow start\n" }

          it('asks') { expect(result).to eq job }
        end

        context 'when claude asks for the disclaimer' do
          let(:out) { "#{disclaimer}\n" }

          it('raises the yolo hint') { expect { result }.to yolo }
        end

        context 'when claude fails for another reason on a terminal' do
          let(:out) { "no room\n" }

          it('raises it without asking') { expect { result }.to no_room }
        end
      end
    end
  end
end
