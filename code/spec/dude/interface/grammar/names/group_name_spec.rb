require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/group_name'

module Dude
  module Interface
    module Grammar
      describe Names::GroupName do
        let(:names) do
          ['kiwi', 'heron ⑂ pear', 'lime.birch', 'fig.maple', 'pear.maple']
        end

        let(:sut) { described_class.new(names) }

        context 'with a full name' do
          let(:got) { sut.named(%w[kiwi]) }

          it('keeps it') { expect(got).to eq('kiwi') }
        end

        context 'with a full name in three parts' do
          let(:got) { sut.named(['heron', '⑂', 'pear']) }

          it('joins the parts') { expect(got).to eq('heron ⑂ pear') }
        end

        context 'with two words that are a joined name' do
          let(:got) { sut.named(%w[heron pear]) }

          it('joins them with the mark') { expect(got).to eq('heron ⑂ pear') }
        end

        context 'with two words that name no dude' do
          let(:got) { sut.named(%w[kiwi fig]) }

          it('is no name') { expect(got).to be_nil }
        end

        context 'with three words that join to a name' do
          let(:names) { super() + ['a ⑂ b ⑂ c'] }
          let(:got) { sut.named(%w[a b c]) }

          it('joins only two words') { expect(got).to be_nil }
        end

        context 'with one plain word' do
          let(:got) { sut.named(%w[birch]) }

          it('finds the dude by role') { expect(got).to eq('lime.birch') }
        end

        context 'with one word that is a joined role' do
          let(:got) { sut.named(%w[pear]) }

          it('finds the dude by its mark') { expect(got).to eq('heron ⑂ pear') }
        end

        context 'with a role that is more than one dude' do
          let(:got) { sut.named(%w[maple]) }
          let(:text) do
            'more than one dude named maple: fig.maple, pear.maple'
          end

          it('refuses') { expect { got }.to raise_error(Refusal, text) }
        end

        context 'with a role no dude has' do
          let(:got) { sut.named(%w[nope]) }
          let(:text) { 'no dude named nope' }

          it('refuses') { expect { got }.to raise_error(Refusal, text) }
        end

        context 'with a command word and no mark' do
          let(:got) { sut.named(%w[on]) }

          it('is no name') { expect(got).to be_nil }
        end

        context 'with words that are no plain name' do
          let(:names) { super() + ['lime.on', 'lime.*', 'lime.-x', 'lime.3'] }

          context 'with a command word and a mark' do
            let(:got) { sut.named(%w[on], marked: true) }

            it('finds the dude by role') { expect(got).to eq('lime.on') }
          end

          context 'with a star' do
            let(:got) { sut.named(%w[*]) }

            it('is no name') { expect(got).to be_nil }
          end

          context 'with a dash word' do
            let(:got) { sut.named(%w[-x]) }

            it('is no name') { expect(got).to be_nil }
          end

          context 'with a number' do
            let(:got) { sut.named(%w[3]) }

            it('is no name') { expect(got).to be_nil }
          end
        end
      end
    end
  end
end
