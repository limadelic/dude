require_relative '../../../spec_helper'
require 'dude/interface/pomo/alert'

module Dude
  module Interface
    module Pomo
      describe Alert do
        let(:alert) { described_class.new(%w[-sound]) }
        let(:work) { phase('work') }

        before { stub(Dice).pick { |texts| texts.first } }

        def phase(label)
          Object.new.tap { |obj| stub(obj).break? { label != 'work' } }
        end

        def ran(flags) = described_class.new(flags).calls(work).map(&:first)

        def said(what) = alert.calls(what).last.last

        {
          [] => %w[afplay osascript],
          %w[-sound] => %w[osascript],
          %w[-msg] => %w[afplay],
          %w[-sound -msg] => []
        }.each do |flags, names|
          it "runs #{names} with the flags #{flags}" do
            expect(ran(flags)).to eq names
          end
        end

        {
          'work' => 'REFRESH 🔋',
          'break' => 'FOCUS 🎯',
          'long break' => 'FOCUS 🎯'
        }.each do |label, text|
          it "shows the first text of #{label} alert as #{text}" do
            expect(said(phase(label))).to include("TIME TO #{text}")
          end
        end

        it 'shows the title of the pomo' do
          expect(alert.calls(work).last.last).to include('with title "🍅  POMO"')
        end

        it 'gives up after 300 seconds' do
          expect(alert.calls(work).last.last).to include('giving up after 300')
        end

        context 'with the sound to the child' do
          before do
            mock(Shell)
              .capture2('afplay', '/System/Library/Sounds/Glass.aiff')
          end

          it 'hands the sound to the child' do
            described_class.new(%w[-msg]).ring(work)
          end
        end
      end
    end
  end
end
