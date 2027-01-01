require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/retirement'

module Dude
  module Dudes
    module Dom
      describe Retirement do
        let(:sut) { described_class.new(name, registry) }
        let(:name) { 'zulu' }
        let(:registry) { Object.new }
        let(:roster) { Object.new }
        let(:doms) { { 'zulu' => { 'label' => '~/dom/zulu  🦓' } } }

        before do
          stub(registry).doms { doms }
          stub(Roster).new { roster }
        end

        describe '#remove' do
          before do
            mock(roster).remove('doms', 'zulu')
            mock(Terminal).puts('removed: 🦓 zulu')
          end

          it('marks the dom, then prints it') { sut.remove }
        end

        describe '#restore' do
          context 'when the dom is marked' do
            let(:doms) do
              { 'zulu' => { 'label' => '~/dom/zulu🦓', 'removed' => true } }
            end

            before do
              mock(roster).restore('doms', 'zulu')
              mock(Terminal).puts('back: 🦓 zulu')
            end

            it('unmarks the dom, then prints it') { sut.restore }
          end

          context 'when the dom is not marked' do
            before do
              dont_allow(roster).restore
              dont_allow(Terminal).puts
            end

            it('prints nothing') { sut.restore }
          end
        end

        describe 'a fork with no icon of its own' do
          let(:name) { 'fig ⑂ feat' }
          let(:doms) do
            {
              'fig' => { 'label' => '~/dom/fig  🔴' },
              'fig ⑂ feat' => {
                'label' => '~/dom/fig ⑂ feat', 'removed' => true
              }
            }
          end

          describe '#remove' do
            before do
              mock(roster).remove('doms', 'fig ⑂ feat')
              mock(Terminal).puts('removed: fig ⑂ feat')
            end

            it('prints the removed fork with no icon') { sut.remove }
          end

          describe '#restore' do
            before do
              mock(roster).restore('doms', 'fig ⑂ feat')
              mock(Terminal).puts('back: fig ⑂ feat')
            end

            it('prints the restored fork with no icon') { sut.restore }
          end
        end
      end
    end
  end
end
