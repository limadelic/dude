require_relative '../../spec_helper'
require 'dude/minion/saved'

module Dude
  describe Minion::Saved do
    let(:record) { Object.new }
    let(:sut) { described_class.new(record) }
    let(:timeout) { { 'default' => 7 } }
    let(:pictures) { nil }

    def expect_put(want)
      mock(record).put('timeout') do |&block|
        expect(block.call(timeout)).to eq want
      end
    end

    describe '#of' do
      context 'with a timeout saved' do
        before { stub(record).part('timeout') { timeout } }

        it('is the saved time') { expect(sut.of('a', nil).first).to eq 7 }
      end

      context 'with no timeout saved' do
        before { stub(record).part('timeout') { nil } }

        it('is 5 minutes') { expect(sut.of('a', nil).first).to eq 5 }
      end
    end

    describe '#change' do
      context 'with minutes' do
        let(:timeout) { { 'default' => 7 } }
        let(:changed) { { 'default' => 7, 'dudes' => { 'otter' => 3 } } }

        before { expect_put(changed) }

        it('sets the time of the dude') { sut.change(:dude, 'otter', 3) }
      end

      context 'without minutes' do
        let(:timeout) { { 'default' => 7, 'dudes' => { 'otter' => 3 } } }
        let(:changed) { { 'default' => 7, 'dudes' => {} } }

        before { expect_put(changed) }

        it('takes the time of the dude') { sut.change(:dude, 'otter', nil) }
      end

      context 'with other dudes' do
        let(:timeout) { { 'dudes' => { 'crow' => 4 } } }
        let(:changed) { { 'dudes' => { 'crow' => 4, 'otter' => 3 } } }

        before { expect_put(changed) }

        it('keeps the other dudes') { sut.change(:dude, 'otter', 3) }
      end

      context 'without minutes and other dudes' do
        let(:timeout) { { 'dudes' => { 'crow' => 4, 'otter' => 3 } } }
        let(:changed) { { 'dudes' => { 'crow' => 4 } } }

        before { expect_put(changed) }

        it('keeps the other dudes') { sut.change(:dude, 'otter', nil) }
      end
    end

    describe '#pictures' do
      context 'with pictures saved' do
        before { stub(record).part('pictures') { ['walter'] } }

        it('lists them') { expect(sut.pictures).to eq ['walter'] }
      end

      context 'with none saved' do
        before { stub(record).part('pictures') { nil } }

        it('is empty') { expect(sut.pictures).to eq [] }
      end
    end

    describe '#rename_dudes' do
      let(:names) { { 'otter' => 'crow' } }
      let(:moved) { { 'dudes' => { 'crow' => 3 } } }
      let(:cards) { nil }
      let(:new_pics) { [] }
      let(:new_cards) { nil }

      def expect_block(key, input, want)
        mock(record).put(key) do |&block|
          expect(block.call(input)).to eq want
        end
      end

      before do
        expect_block('pictures', pictures, new_pics)
        expect_block('cards', cards, new_cards)
      end

      context 'with the time of the dude' do
        let(:timeout) { { 'dudes' => { 'otter' => 3 } } }

        before { expect_put(moved) }

        it('moves it to the new name') { sut.rename_dudes(names) }
      end

      context 'with the dude in the pictures' do
        let(:timeout) { nil }
        let(:pictures) { ['otter', 'walter'] }
        let(:new_pics) { ['crow', 'walter'] }

        before { expect_put({}) }

        it('moves it in place') { sut.rename_dudes(names) }
      end

      context 'when the new name has a time already' do
        let(:timeout) { { 'dudes' => { 'otter' => 3, 'crow' => 9 } } }

        before { expect_put(moved) }

        it('keeps the moved time') { sut.rename_dudes(names) }
      end

      context 'with other entries' do
        let(:timeout) { { 'default' => 7, 'dudes' => { 'otter' => 3 } } }
        let(:kept) { { 'default' => 7, 'dudes' => { 'crow' => 3 } } }
        let(:pictures) { ['walter'] }
        let(:new_pics) { ['walter'] }

        before { expect_put(kept) }

        it('keeps the rest') { sut.rename_dudes(names) }
      end

      context 'with the cards of the dude' do
        let(:timeout) { nil }
        let(:cards) { 'otter' }
        let(:new_cards) { 'crow' }

        before { expect_put({}) }

        it('moves the cards to the new name') { sut.rename_dudes(names) }
      end
    end

    describe '#cards' do
      before { stub(record).part('cards') { 'robin' } }

      it('is the owner of the cards') { expect(sut.cards).to eq 'robin' }
    end
  end
end
