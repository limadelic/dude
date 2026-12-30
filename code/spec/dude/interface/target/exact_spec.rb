require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/exact'

module Dude
  module Interface
    module Target
      describe Exact do
        let(:sut) { described_class.new(roster, names) }
        let(:roster) do
          {
            'rec.kent' => { 'id' => 'a1', 'dom' => 'rec', 'type' => 'idol' },
            'rec.kent ⑂ sprig' => {
              'id' => 'a2', 'dom' => 'rec', 'parent' => 'rec.kent',
              'fork' => 'sprig'
            },
            'oak' => { 'id' => 'b1', 'dom' => 'oak', 'type' => 'core' },
            'oak ⑂ sprout' => {
              'id' => 'b2', 'dom' => 'oak', 'parent' => 'oak',
              'fork' => 'sprout'
            },
            'fern' => { 'id' => 'c1', 'dom' => 'moss', 'type' => 'solo' }
          }
        end
        let(:names) { roster.keys + ['oak ⑂ bloom'] }

        def verify(name, kind = type)
          sut.verify!(kind, name)
        end

        def refusal(name, kind = type)
          verify(name, kind)
        rescue SystemExit => e
          e
        end

        describe 'idol' do
          let(:type) { 'idol' }

          context 'by its full name' do
            it('passes') { expect(verify('rec.kent')).to be_nil }
          end

          context 'by its role' do
            it('passes') { expect(verify('kent')).to be_nil }
          end

          context 'an unknown name' do
            let(:text) { 'no idol named gecko' }

            it('aborts') { expect(refusal('gecko').message).to eq text }
            it('exits 1') { expect(refusal('gecko').status).to eq 1 }
          end

          context 'a partial role' do
            let(:text) { 'no idol named ken' }

            it('aborts') { expect(refusal('ken').message).to eq text }
          end

          context 'a name that is only a fork' do
            let(:text) { 'no idol named sprig' }

            it('aborts') { expect(refusal('sprig').message).to eq text }
          end

          context 'a solo name' do
            let(:text) { 'no idol named fern' }

            it('aborts') { expect(refusal('fern').message).to eq text }
          end
        end

        describe 'solo' do
          let(:type) { 'solo' }

          context 'by its exact name' do
            it('passes') { expect(verify('fern')).to be_nil }
          end

          context 'an idol name given for another type' do
            let(:text) { 'no solo named rec.kent' }

            it('aborts') { expect(refusal('rec.kent').message).to eq text }
          end

          context 'a role' do
            let(:text) { 'no solo named kent' }

            it('aborts') { expect(refusal('kent').message).to eq text }
          end

          context 'an unknown name' do
            let(:text) { 'no solo named gecko' }

            it('aborts') { expect(refusal('gecko').message).to eq text }
          end
        end

        describe 'fork' do
          let(:type) { 'fork' }

          context 'by its full name' do
            it('passes') { expect(verify('oak ⑂ sprout')).to be_nil }
          end

          context 'a live fork with no row by its full name' do
            let(:text) { 'no fork named oak ⑂ bloom' }

            it('aborts') { expect(refusal('oak ⑂ bloom').message).to eq text }
          end

          context 'by its suffix' do
            it('passes') { expect(verify('sprig')).to be_nil }
          end

          context 'a live fork with no row by its suffix' do
            let(:text) { 'no fork named bloom' }

            it('aborts') { expect(refusal('bloom').message).to eq text }
          end

          context 'a suffix that is only a dude name' do
            let(:text) { 'no fork named moss' }

            it('aborts') { expect(refusal('moss').message).to eq text }
          end

          context 'a fork given by its parent' do
            let(:text) { 'no fork named oak' }

            it('aborts') { expect(refusal('oak').message).to eq text }
          end

          context 'an unknown name' do
            let(:text) { 'no fork named gecko' }

            it('aborts') { expect(refusal('gecko').message).to eq text }
          end

          context 'with no names given' do
            let(:sut) { described_class.new(roster) }

            it('passes by its suffix') { expect(verify('sprig')).to be_nil }
          end

          context 'with names that leave the fork out' do
            let(:sut) { described_class.new(roster, []) }
            let(:text) { 'no fork named sprig' }

            it('aborts') { expect(refusal('sprig').message).to eq text }
          end
        end

        describe 'a dude' do
          context 'an unknown name' do
            let(:text) { 'no dude named gecko' }
            let(:refused) { refusal('gecko', Filters::NAMED) }

            it('aborts') { expect(refused.message).to eq text }
          end
        end
      end
    end
  end
end
