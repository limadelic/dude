require_relative '../../spec_helper'
require 'dude/interface/bar'

module Dude
  module Interface
    describe Bar do
      let(:state) { Object.new }
      let(:switch) { Object.new }
      let(:pieces) { Object.new }
      let(:show) { Object.new }
      let(:mark) { Object.new }
      let(:sut) do
        described_class.new(
          state: state, switch: switch, pieces: pieces, show: show, mark: mark
        )
      end
      let(:usage) do
        "Usage: dude bar [on|off|PIECE...|PIECE on|off|sort [PIECE...]]\n" \
        'pieces: brain pomo sun moon models account'
      end
      let(:nope) do
        'no piece named nope, pick from: brain, pomo, sun, moon, ' \
        'models, account'
      end

      def answer(*words)
        sut.run(words)
      rescue SystemExit => e
        e.message
      end

      before { stub(state).names { %w[context models] } }

      it('prints the usage for three words') do
        expect_abort(usage) { sut.run(%w[models on off]) }
      end

      it('prints the usage for three words with a bad one') do
        expect_abort(usage) { sut.run(%w[nope on off]) }
      end

      it('names a bad word after a switch') do
        expect_abort(nope) { sut.run(%w[on nope]) }
      end

      it('names a bad word') { expect_abort(nope) { sut.run(%w[nope]) } }

      it('names a bad word after a piece') do
        expect_abort(nope) { sut.run(%w[brain nope]) }
      end

      context 'with a name' do
        before { mock(show).named('lark') { :named } }

        it('shows the bar of the name') do
          expect(sut.named('lark')).to eq :named
        end
      end

      context 'with pieces of a name' do
        let(:drawn) { sut.named('lark', 'brain', 'models') }

        before { mock(show).named('lark', 'context', 'models') { :pieces } }

        it('shows the pieces in the order typed') do
          expect(drawn).to eq :pieces
        end
      end

      let(:bad_named) { sut.named('lark', 'nope') }

      it('names a bad piece of a name') { expect_abort(nope) { bad_named } }

      context 'with two pieces in the order typed' do
        before { stub(show).run(%w[models context]) { :pieces } }

        it('shows them') { expect(answer('models', 'brain')).to eq :pieces }
      end

      let(:among) { sut.run(%w[brain models nope]) }

      it('names a bad word among pieces') { expect_abort(nope) { among } }

      context 'with a word for each part' do
        before do
          stub(show).run([]) { :bar }
          stub(show).run(%w[context]) { :brain }
          stub(switch).on { :on }
          stub(switch).off { :off }
          stub(pieces).set('brain', 'off') { :set }
          stub(pieces).sort(%w[models context]) { :sorted }
          stub(pieces).sort([]) { :listed }
        end

        it('shows the bar') { expect(answer).to eq :bar }
        it('shows a piece') { expect(answer('brain')).to eq :brain }
        it('goes on') { expect(answer('on')).to eq :on }
        it('goes off') { expect(answer('off')).to eq :off }
        it('sets a piece') { expect(answer('brain', 'off')).to eq :set }

        let(:sorting) { answer('sort', 'models', 'brain') }

        it('sorts by the words of the pieces') { expect(sorting).to eq :sorted }

        it('sorts no names') { expect(answer('sort')).to eq :listed }
      end

      context 'with an icon for the account' do
        before { stub(mark).set('🎪') { :marked } }

        it('sets the mark') { expect(answer('account', '🎪')).to eq :marked }
      end

      describe '.piece?' do
        let(:name_piece) { described_class.piece?('context') }
        let(:shown_piece) { described_class.piece?('brain') }
        let(:switch_piece) { described_class.piece?('on') }
        let(:switch_word) { described_class.word?('off') }

        it('knows a piece by its name') { expect(name_piece).to be(true) }
        it('knows a piece by its shown word') do
          expect(shown_piece).to be(true)
        end
        it('knows no switch as a piece') { expect(switch_piece).to be(false) }
        it('knows a switch as a word') { expect(switch_word).to be(true) }
      end
    end
  end
end
