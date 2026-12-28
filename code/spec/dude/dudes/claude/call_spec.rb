require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

module Dude
  module Dudes
    class Claude
      describe Call do
        let(:folder) { '/fixture/dom/fig' }
        let(:unset) do
          { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
        end
        let(:command) { [unset, 'claude', 'stop', '1a2b3c4d'] }
        let(:status) { Object.new }
        let(:ok) { true }
        let(:exists) { true }
        let(:out) { "stopped 1a2b3c4d\n" }
        let(:err) { '' }
        let(:sut) { described_class.new }
        let(:result) { sut.run('stop', '1a2b3c4d', chdir: folder) }
        let(:failed) { Failed }
        let(:missing) { Missing }
        let(:gone) { raise_error(failed, "no folder #{folder}") }
        let(:no_room) { raise_error(failed, 'no room') }
        let(:slow) { raise_error(failed, 'warning: slow start') }
        let(:full) { raise_error(failed, 'full ⑂') }
        let(:spawned) { [out, err, status] }

        before do
          stub(Files).directory?(folder) { exists }
          stub(status).success? { ok }
          stub(Shell).capture3(*command, chdir: folder) { spawned }
        end

        it('runs claude with no model, returns output') do
          expect(result).to eq out
        end

        context 'when no folder is given' do
          let(:folder) { '.' }
          let(:result) { sut.run('stop', '1a2b3c4d') }

          it('runs claude in the current folder') { expect(result).to eq out }
        end

        context 'when the folder is empty' do
          let(:folder) { nil }
          let(:exists) { false }

          it('checks no folder') { expect(result).to eq "stopped 1a2b3c4d\n" }
        end

        context 'when the output is US-ASCII' do
          let(:out) { "stopped 1a2b3c4d\n".dup.force_encoding('US-ASCII') }

          let(:coding) { result.encoding }

          it('returns the output as UTF-8') do
            expect(coding).to eq Encoding.find('UTF-8')
          end
        end

        context 'when claude succeeds with a warning on stderr' do
          let(:err) { "warning: slow start\n" }

          it('returns stdout when stderr has a warning') do
            expect(result).to eq out
          end
        end

        context 'when the folder does not exist' do
          let(:exists) { false }

          before { dont_allow(Shell).capture3 }

          it('raises Failed for a gone folder') { expect { result }.to gone }
        end

        context 'when claude is not on the PATH' do
          let(:spawned) { nil }

          it('raises Missing') { expect { result }.to raise_error(missing) }
        end

        context 'when claude fails' do
          let(:ok) { false }
          let(:out) { "starting\nno room\n" }
          let(:error) do
            result
          rescue failed => e
            e
          end

          it('raises the last line claude printed') do
            expect { result }.to no_room
          end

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
    end
  end
end
