require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/store'

module Dude
  module Dudes
    module Dom
      describe Store do
        let(:alpha_path) { '/home/user/dev/alpha' }
        let(:dude_doms) do
          {
            'alpha' => {
              'label' => '~/dom/alpha🅰',
              'path' => alpha_path,
              'don' => 'alpha'
            },
            'beta' => { 'label' => "~/dom/beta🏝\uFE0F" }
          }
        end
        let(:beta_dom) { dude_doms['beta'] }
        let(:fork_dom) { { 'label' => '🌱 fig ⑂ feat' } }
        let(:key_dom) { { 'emoji' => '🍐', 'label' => '~/dom/fig🔴' } }
        let(:spaced_dom) { { 'label' => '~/dom/fig  🔴' } }
        let(:legacy_dom) { { 'label' => '~/dom/fig🔴⑂feat' } }
        let(:plain_dom) { { 'label' => 'plain' } }
        let(:removed_dom) { { 'label' => '🌳 elm', 'removed' => true } }
        let(:struck_elm) { "\e[2;9m🌳 elm\e[0m" }
        let(:forks) { ['fig', 'oak', 'fig ⑂ feat', 'fig ⑂ dew'] }
        let(:ordered) { ['fig', 'fig ⑂ dew', 'fig ⑂ feat', 'oak'] }
        let(:orphans) { ['oak', 'fig ⑂ feat', 'dew'] }

        describe '.emoji' do
          it 'leaves out the fork mark' do
            expect(described_class.emoji(fork_dom)).to eq('🌱')
          end

          it 'gives the emoji key when there is one' do
            expect(described_class.emoji(key_dom)).to eq('🍐')
          end

          it 'reads the icon of a label with a space' do
            expect(described_class.emoji(spaced_dom)).to eq('🔴')
          end

          it 'reads the icon of an old fork label' do
            expect(described_class.emoji(legacy_dom)).to eq('🔴')
          end
        end

        describe '.icon' do
          it 'gives no icon for a dom that is not listed' do
            expect(described_class.icon('nobody', {})).to eq('')
          end
        end

        describe '.order' do
          it 'puts each fork right after its parent, forks by name' do
            expect(described_class.order(forks)).to eq(ordered)
          end

          it 'keeps a fork whose parent is not listed in its place' do
            expect(described_class.order(orphans)).to eq(orphans)
          end
        end

        describe '.header' do
          let(:shown) { described_class.header(beta_dom, 'beta') }
          let(:text) { "🏝\uFE0F beta" }

          it('puts the dom emoji before the text') { expect(shown).to eq text }

          it 'drops the space when the dom has no emoji' do
            expect(described_class.header(plain_dom, 'plain')).to eq('plain')
          end

          it 'strikes the header of a removed dom' do
            expect(described_class.header(removed_dom, 'elm')).to eq(struck_elm)
          end
        end
      end
    end
  end
end
