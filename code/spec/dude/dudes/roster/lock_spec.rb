require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/lock'

module Dude
  module Dudes
    describe Roster::Lock do
      let(:sut) { described_class.new('/fig/roster.json') }
      let(:folder) { Object.new }
      let(:work) { Object.new }

      before do
        mock(Files).mkdir_p('/fig').ordered
        mock(Files).open('/fig') { folder }.ordered
        mock(Files).lock(folder).ordered
      end

      context 'when the work is done' do
        before do
          mock(work).call { 7 }.ordered
          mock(folder).close.ordered
        end

        it('gives back the value') { expect(sut.hold { work.call }).to eq(7) }
        it('runs the work inside the lock') { sut.hold { work.call } }
      end

      context 'when the work raises' do
        before do
          mock(work).call { raise 'boom' }.ordered
          mock(folder).close.ordered
        end

        it('closes it') do
          expect { sut.hold { work.call } }.to raise_error('boom')
        end
      end
    end

    describe Roster::Lock, 'when the folder cannot be made' do
      let(:sut) { described_class.new('/fig/roster.json') }

      before { stub(Files).mkdir_p('/fig') { raise 'no' } }

      it('raises the error') { expect { sut.hold { 1 } }.to raise_error('no') }
    end
  end
end
