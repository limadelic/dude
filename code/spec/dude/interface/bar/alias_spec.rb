require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/bar/state'

module Dude
  module Interface
    describe Bar::State do
      it 'maps brain to context' do
        expect(described_class.expand('brain')).to eq(%w[context])
      end

      it 'maps usage to sun and moon' do
        expect(described_class.expand('usage')).to eq(%w[sun moon])
      end

      it 'keeps other words' do
        expect(described_class.expand('pomo')).to eq(%w[pomo])
      end

      it 'shows context as brain' do
        expect(described_class.shown('context')).to eq('brain')
      end

      it 'shows other names as they are' do
        expect(described_class.shown('pomo')).to eq('pomo')
      end
    end
  end
end
