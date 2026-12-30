require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/bar/line/context'

module Dude
  module Interface
    describe Bar::Line::Context do
      before { stub(Env).[]('TERMINAL_EMULATOR') { nil } }

      def bar(pct, base)
        described_class.new(pct, base).to_s[/🧠 ([█▓░]+)/, 1]
      end

      it 'shows no shaded cell at the base' do
        expect(bar(44, 44)).to eq('████░░░░░')
      end

      it 'adds one shaded cell above a base that fills the same cells' do
        expect(bar(45, 44)).to eq('████▓░░░░')
      end

      it 'keeps one shaded cell when a full bar is above the base' do
        expect(bar(98, 97)).to eq('████████▓')
      end

      it 'shows a full solid bar at the base of 100%' do
        expect(bar(100, 100)).to eq('█████████')
      end

      it 'shows the base in solid cells and the rest in shaded cells' do
        expect(bar(74, 30)).to eq('███▓▓▓▓░░')
      end

      it 'shows 9% as one solid cell' do
        expect(bar(9, 9)).to eq('█░░░░░░░░')
      end
    end
  end
end
