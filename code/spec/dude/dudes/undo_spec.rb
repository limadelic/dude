require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/undo'

describe Dude::Dudes::Undo do
  include RR::DSL

  let(:first) { Object.new }
  let(:second) { Object.new }
  let(:error) { RuntimeError.new('boom') }
  let(:work) { proc { raise error } }
  let(:sut) { described_class.new(first, second) }

  context 'when the work is done' do
    let(:work) { proc { 1 } }

    it 'returns nil' do
      expect(sut.call(&work)).to be_nil
    end

    it 'drops nothing' do
      dont_allow(Dude::Dudes::Hush).each
      sut.call(&work)
    end
  end

  context 'when the work fails' do
    context 'and the undo is stubbed' do
      before do
        stub(Dude::Dudes::Hush).quiet
        stub(Dude::Dudes::Hush).each([first, second]) { |items, &block| items.each(&block) }
        stub(first).drop
        stub(second).drop
      end

      it 'returns the same error' do
        expect(sut.call(&work)).to be(error)
      end

      context 'with an interrupt' do
        let(:error) { Interrupt.new }

        it 'returns an interrupt' do
          expect(sut.call(&work)).to be_a(Interrupt)
        end
      end
    end

    context 'and the order of the drops is mocked' do
      before do
        stub(Dude::Dudes::Hush).quiet
        stub(Dude::Dudes::Hush).each([first, second]) { |items, &block| items.each(&block) }
      end

      it 'drops the items in their order' do
        mock(first).drop.ordered
        mock(second).drop.ordered
        sut.call(&work)
      end
    end

    context 'and the quiet is mocked' do
      before do
        stub(Dude::Dudes::Hush).each([first, second]) { |items, &block| items.each(&block) }
        stub(first).drop
        stub(second).drop
      end

      it 'makes the signals quiet' do
        mock(Dude::Dudes::Hush).quiet
        sut.call(&work)
      end
    end
  end

  context 'when the undo fails' do
    before do
      stub(Dude::Dudes::Hush).quiet
      stub(Dude::Dudes::Hush).each { raise 'stuck' }
    end

    it 'raises the error of the undo' do
      expect { sut.call(&work) }.to raise_error('stuck')
    end
  end
end
