require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/stamp'

describe Dude::Local::Stamp do
  let(:sut) { described_class.new(time) }
  let(:time) { Time.utc(2026, 11, 18, 19, 33) }

  describe '#call' do
    it 'prints the month, day and clock of the time' do
      expect(sut.call).to eq('Nov 18 7:33 PM')
    end

    context 'when the time is just after midnight' do
      let(:time) { Time.utc(2026, 1, 5, 0, 5) }

      it 'prints twelve as the hour' do
        expect(sut.call).to eq('Jan 5 12:05 AM')
      end
    end

    context 'when the time is noon' do
      let(:time) { Time.utc(2026, 1, 5, 12, 0) }

      it 'prints PM' do
        expect(sut.call).to eq('Jan 5 12:00 PM')
      end
    end
  end
end
