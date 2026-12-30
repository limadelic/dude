require_relative '../../../spec_helper'
require 'dude/interface/pomo/phase'

module Dude
  module Interface
    module Pomo
      describe Phase do
        def parts(label) = described_class.named(label).parts

        it 'starts with work of round 1' do
          expect(described_class.first.parts).to eq(['work', 25, 1])
        end

        it 'gives the seconds of its minutes' do
          expect(described_class.first.seconds).to eq(1500)
        end

        it 'gives the seconds of a break' do
          expect(described_class.named('break').seconds).to eq(300)
        end

        it 'gives the seconds of a long break' do
          expect(described_class.named('long break').seconds).to eq(900)
        end

        {
          ['work', 25, 1] => ['break', 5, 1],
          ['break', 5, 1] => ['work', 25, 2],
          ['work', 25, 3] => ['break', 5, 3],
          ['work', 25, 4] => ['long break', 15, 1],
          ['long break', 15, 1] => ['work', 25, 1]
        }.each do |from, to|
          it "goes from #{from[0]} to #{to[0]} of round #{to[2]}" do
            expect(described_class.new(*from).next.parts).to eq(to)
          end
        end

        [
          ['work', 25, 1],
          ['break', 5, 1],
          ['long break', 15, 1]
        ].each do |label, minutes, round|
          it "gets the #{label} phase by its label" do
            expect(parts(label)).to eq([label, minutes, round])
          end
        end

        let(:brk) { described_class.new('break', 5, 1) }
        let(:round_two) { described_class.new('work', 25, 2) }

        it 'is equal to a phase of the same label, minutes and round' do
          expect(brk).to eq(described_class.named('break'))
        end

        it 'is not equal to a phase of another round' do
          expect(described_class.first).not_to eq(round_two)
        end

        it 'gets nil for an unknown label' do
          expect(described_class.named('sideways')).to be_nil
        end

        it 'is no break for work' do
          expect(described_class.named('work')).not_to be_break
        end

        it 'is a break for break' do
          expect(described_class.named('break')).to be_break
        end

        it 'is a break for long break' do
          expect(described_class.named('long break')).to be_break
        end
      end
    end
  end
end
