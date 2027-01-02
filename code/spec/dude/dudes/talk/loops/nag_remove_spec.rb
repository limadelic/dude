require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/nag_remove'
require_relative '../../../../../lib/dude/claude/job/state_file'

module Dude
  module Dudes
    describe Talk::Loops::NagRemove do
      let(:path) { '/fixture/home/.claude/jobs/a1b2c3d4/state.json' }
      let(:other) { '/fixture/home/.claude/jobs/b2c3d4e5/state.json' }
      let(:rows) {
        [['sonos', '1h', 'stuck', path], ['alpha', '2d', 'waits', other]]
      }
      let(:file) { Object.new }
      let(:finished) { Talk::Loops::NagRemove::FINISHED }
      let(:lines) { ['1  sonos  1h  stuck', '2  alpha  2d  waits'] }
      let(:sut) { described_class.new(rows, lines) }

      describe 'rm 1' do
        before do
          mock(Claude::Job::StateFile).new(path) { file }
          mock(file).merge(finished)
        end

        it('prints the row it cut') { expect(sut.call([1])).to eq([lines[0]]) }
      end

      describe 'rm 1 1' do
        before do
          mock(Claude::Job::StateFile).new(path) { file }
          mock(file).merge(finished)
        end

        it('prints it once') { expect(sut.call([1, 1])).to eq([lines[0]]) }
      end

      describe 'rm 1 2' do
        let(:go) { sut.call([1, 2]) }

        before do
          mock(Claude::Job::StateFile).new(path) { file }.ordered
          mock(Claude::Job::StateFile).new(other) { file }.ordered
          mock(file).merge(finished).times(2)
        end

        it('clears every chosen job, in order') { expect(go).to eq(lines) }
      end

      describe 'rm 2 1' do
        let(:go) { sut.call([2, 1]) }

        before do
          mock(Claude::Job::StateFile).new(other) { file }.ordered
          mock(Claude::Job::StateFile).new(path) { file }.ordered
          mock(file).merge(finished).times(2)
        end

        it('keeps the order given') { expect(go).to eq(lines.reverse) }
      end

      describe 'no such nag' do
        let(:go) { sut.call(numbers) }

        before { dont_allow(Claude::Job::StateFile).new }

        context 'past the last row' do
          let(:numbers) { [1, 9] }
          let(:text) { 'no nag 9' }

          it('raises for nag 9') do
            expect { go }.to raise_error(Talk::Loops::NagRemove::Error, text)
          end
        end

        context 'at zero' do
          let(:numbers) { [0] }
          let(:text) { 'no nag 0' }

          it('raises for nag 0') do
            expect { go }.to raise_error(Talk::Loops::NagRemove::Error, text)
          end
        end

        context 'not a number' do
          let(:numbers) { ['x'] }
          let(:text) { 'no nag x' }

          it('raises for nag x') do
            expect { go }.to raise_error(Talk::Loops::NagRemove::Error, text)
          end
        end

        context 'negative' do
          let(:numbers) { [-1] }
          let(:text) { 'no nag -1' }

          it('raises for nag -1') do
            expect { go }.to raise_error(Talk::Loops::NagRemove::Error, text)
          end
        end
      end

      describe 'rm on a session waiting on a prompt (nag ⑂ plum)' do
        let(:rows) {
          [
            [
              'nag ⑂ plum', '1h', 'permission prompt: approve Bash: ls',
              path, true
            ],
            ['alpha', '2d', 'waits', other, false]
          ]
        }
        let(:attach) { ['nags: 1 waits on a prompt, attach to answer'] }
        let(:one) { sut.call([1]) }
        let(:two) { sut.call([1, 2]) }
        let(:twice) { sut.call([1, 1]) }

        before { dont_allow(Claude::Job::StateFile).new(path) }

        it('prints the attach line, writes nothing') do
          expect(one).to eq(attach)
        end
        it('prints one line for a repeat') { expect(twice).to eq(attach) }

        describe 'rm 1 2' do
          before do
            mock(Claude::Job::StateFile).new(other) { file }
            mock(file).merge(finished)
          end

          it('prints the attach line and the row cut') do
            expect(two).to eq(attach + [lines[1]])
          end
          it('clears the other row') { expect(two).to eq(attach + [lines[1]]) }
        end
      end
    end
  end
end
