require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/tokens/base'

module Dude
  module StatusLine
    module Tokens
      describe Base do
        let(:path) { '/fixture/session.jsonl' }
        let(:session) { { 'transcript_path' => path } }
        let(:log) { Object.new }
        let(:percentage) { Object.new }
        let(:state) { {} }
        let(:sut) { described_class.new(session, percentage, state) }

        before { mock(Log).new(path) { log } }

        def ticked = sut.tap(&:tick).state

        describe '#tick' do
          context 'with the base tokens in the log' do
            before do
              mock(log).advance({}) { { 'tokens' => 50_100, 'mark' => nil } }
              mock(percentage).of(50_100) { 30 }
            end

            it('shows the share of the base') { expect(sut.tick).to eq(30) }

            it('keeps the base tokens') do
              expect(ticked['tokens']).to eq(50_100)
            end

            it('sets no floor with a base') do
              expect(ticked['floor']).to be_nil
            end
          end

          context 'with no tokens in the log' do
            before do
              mock(log).advance({}) { { 'mark' => nil } }
              mock(percentage).value { 30 }
            end

            it('shows the value with no tokens') { expect(sut.tick).to eq(30) }
          end

          context 'with a lower floor in the state' do
            let(:state) { { 'mark' => 1, 'floor' => 20 } }

            before do
              mock(log).advance(state) { { 'mark' => 1 } }
              mock(percentage).value { 30 }
            end

            it('keeps the lower floor') { expect(sut.tick).to eq(20) }
          end

          context 'when the mark changes' do
            let(:state) { { 'mark' => 1, 'floor' => 20 } }

            before do
              mock(log).advance(state) { { 'mark' => 2 } }
              mock(percentage).value { 30 }
            end

            it('starts the floor again at a new mark') do
              expect(sut.tick).to eq(30)
            end
          end

          context 'with a state that is not a hash' do
            let(:state) { 'junk' }

            before do
              mock(log).advance({}) { { 'tokens' => 50_100, 'mark' => nil } }
              mock(percentage).of(50_100) { 30 }
            end

            it('starts from an empty state') { expect(sut.tick).to eq(30) }
          end
        end

        describe '#peek' do
          context 'with tokens in the state' do
            let(:state) { { 'tokens' => 50_100 } }

            before { mock(percentage).of(50_100) { 30 } }

            it('shows the share of the tokens') { expect(sut.peek).to eq(30) }
          end

          context 'with a floor and no tokens' do
            let(:state) { { 'floor' => 20 } }

            before { dont_allow(percentage).value }

            it('shows the floor') { expect(sut.peek).to eq(20) }
          end

          context 'with no state' do
            before { mock(percentage).value { 30 } }

            it('shows the value') { expect(sut.peek).to eq(30) }
          end
        end
      end
    end
  end
end
