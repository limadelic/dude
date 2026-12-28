require_relative '../../spec_helper'
require_relative '../../../lib/dude/bar/state'

module Dude
  class Bar
    describe State do
      it 'maps brain to context' do
        expect(described_class.name_of('brain')).to eq('context')
      end

      it 'keeps other words' do
        expect(described_class.name_of('pomo')).to eq('pomo')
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
