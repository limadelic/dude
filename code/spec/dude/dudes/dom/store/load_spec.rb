require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/store'
require_relative '../../../../examples/store_stubs'

module Dude
  module Dudes
    module Dom
      describe Store do
        include_context 'with the doms of the store'

        describe '#load' do
          let(:fork_row) { sut.load.find { |dom| dom['name'] == 'fig ⑂ feat' } }

          it 'lists the doms of the roster' do
            expect(sut.load.map { |dom| dom['name'] }).to eq(%w[alpha beta])
          end

          it 'keeps the label that the roster gives' do
            expect(sut.load.first['label']).to eq('~/dom/alpha🅰')
          end

          it 'keeps the don that the roster gives' do
            expect(sut.load.first['don']).to eq('alpha')
          end

          it 'keeps the path that the roster gives' do
            expect(sut.load.first['path']).to eq(alpha_path)
          end

          it 'has no path when the roster gives only a label' do
            expect(sut.load.last['path']).to be_nil
          end

          context 'when a dom path starts with a tilde' do
            let(:dude_doms) do
              {
                'alpha' => {
                  'label' => '~/dom/alpha🅰', 'path' => '~/fig/alpha'
                }
              }
            end

            let(:path) { sut.load.first['path'] }
            let(:full) { "#{Spec::Home.dir}/fig/alpha" }

            it('gives the full path under the home') { expect(path).to eq full }
          end

          context 'when the roster is read again' do
            before { mock(registry).load.twice }

            it 'reads the roster on each load' do
              2.times { sut.load }
            end
          end

          context 'when a dom has a label and no path' do
            let(:dude_doms) { { 'delta' => { 'label' => '~/dom/delta🎳' } } }
            let(:delta_row) { sut.load.first }
            let(:header) { described_class.header(delta_row, 'delta') }

            it('keeps the emoji header') { expect(header).to eq '🎳 delta' }
          end

          context 'when a dom has no path and no label' do
            let(:dude_doms) { { 'gamma' => {} } }

            it 'lists it with no path' do
              expect(sut.load.first['path']).to be_nil
            end

            it 'lists it by its name' do
              expect(sut.names).to eq(%w[gamma])
            end
          end

          context 'when a fork is listed before its parent' do
            let(:dude_doms) do
              {
                'fig ⑂ feat' => { 'label' => '🌱 fig ⑂ feat' },
                'oak' => { 'label' => '🌳 oak' },
                'fig' => { 'label' => '🔴 fig' }
              }
            end

            it 'lists the fork right after its parent' do
              expect(sut.names).to eq(['oak', 'fig', 'fig ⑂ feat'])
            end
          end

          context 'when a fork has no icon of its own' do
            let(:dude_doms) do
              {
                'fig' => { 'label' => '~/dom/fig  🔴' },
                'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat' }
              }
            end

            it 'gives the fork no icon' do
              expect(fork_row['emoji']).to eq('')
            end
          end

          context 'when a fork has its own icon' do
            let(:dude_doms) do
              {
                'fig' => { 'label' => '~/dom/fig  🔴' },
                'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat 🌱' }
              }
            end

            it 'gives the fork no icon even with its own' do
              expect(fork_row['emoji']).to eq('')
            end
          end

          context 'when the parent of a fork is removed' do
            let(:dude_doms) do
              {
                'fig' => { 'label' => '🔴 fig', 'removed' => true },
                'fig ⑂ feat' => { 'label' => '🌱 fig ⑂ feat' }
              }
            end

            it 'lists the fork marked removed' do
              expect(fork_row['removed']).to be(true)
            end
          end
        end
      end
    end
  end
end
