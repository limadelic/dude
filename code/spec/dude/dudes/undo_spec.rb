require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/undo'

describe Dude::Dudes::Undo do
  include RR::DSL

  let(:sut) { described_class.new(*items) }
  let(:items) { [Object.new, Object.new] }
  let(:hush) { Dude::Dudes::Hush }
  let(:error) { RuntimeError.new('boom') }
  let(:failed) { sut.call { raise error } }

  context 'when the work is done' do
    it 'returns nil' do
      expect(sut.call { 'done' }).to be_nil
    end

    it 'drops nothing' do
      dont_allow(hush).each
      sut.call { 'done' }
    end
  end

  context 'when the work fails' do
    before { stub(hush).each(items) }

    it 'makes the signals quiet' do
      mock(hush).quiet
      failed
    end

    context 'with quiet signals' do
      before { stub(hush).quiet }

      it 'returns the same error' do
        expect(failed).to be(error)
      end

      context 'when it is interrupted' do
        let(:error) { Interrupt.new }

        it 'returns the interrupt' do
          expect(failed).to be(error)
        end
      end
    end
  end

  context 'when the items are dropped' do
    before do
      stub(hush).quiet
      stub(hush).each(items) { |all, &drop| all.each(&drop) }
    end

    it 'drops them in their order' do
      items.each { |item| mock(item).drop.ordered }
      failed
    end
  end

  context 'when the undo fails' do
    before do
      stub(hush).quiet
      stub(hush).each { raise 'stuck' }
    end

    it 'raises the error of the undo' do
      expect { failed }.to raise_error('stuck')
    end
  end
end
