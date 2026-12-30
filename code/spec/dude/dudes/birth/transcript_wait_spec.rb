require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/transcript_wait'

module Dude
  module Dudes
    module Birth
      describe TranscriptWait do
        let(:sut) { described_class.new(id) }
        let(:id) { '1f23195b-1111-4222-8333-444455556666' }
        let(:file) { Object.new }
        let(:step) { 0.1 }

        before do
          mock(Claude::Transcript::Record).new(id) { file }
            .times(answers.size)
          mock(file).exist? { answers.shift }.times(answers.size)
        end

        describe '#call' do
          context 'when the file is there at once' do
            let(:answers) { [true] }

            before { dont_allow(Clock).pause }

            it('returns true') { expect(sut.call).to be true }
            it('looks once') { sut.call }
            it('does not wait') { sut.call }
          end

          context 'when the file is there on a later look' do
            let(:answers) { [false, true] }

            before { mock(Clock).pause(step) }

            it('returns true') { expect(sut.call).to be true }
            it('looks twice') { sut.call }
            it('waits one step before the later look') { sut.call }
          end

          context 'when it takes all 100 looks' do
            before { mock(Clock).pause(step).times(99) }

            context 'when the file is never there' do
              let(:answers) { [false] * 100 }

              it('returns false') { expect(sut.call).to be false }
              it('looks 100 times') { sut.call }
            end

            context 'when the file is there only at the last look' do
              let(:answers) { [false] * 99 + [true] }

              it('returns true') { expect(sut.call).to be true }
            end
          end
        end
      end
    end
  end
end
