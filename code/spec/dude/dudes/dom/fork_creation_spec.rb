require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/fork_creation'

module Dude
  module Dudes
    module Dom
      describe ForkCreation do
        let(:sut) do
          described_class.new('fig ⑂ feat', registry, folder, roster)
        end
        let(:registry) { Object.new }
        let(:retired) { Object.new }
        let(:folder) { Object.new }
        let(:roster) { Object.new }
        let(:parents) do
          { 'fig' => { 'label' => '~/dom/fig🍐', 'path' => '~/dom/fig' } }
        end

        before do
          stub(registry).doms { parents }
          stub(registry).retired { retired }
          stub(retired).doms { doms }
        end

        def status
          sut.call
        rescue SystemExit
          nil
        end

        describe '#call' do
          context 'when the name is free' do
            let(:doms) { {} }
            let(:label) { '~/dom/fig ⑂ feat' }
            let(:row) do
              { 'label' => label, 'path' => '~/dom/fig', 'parent' => 'fig' }
            end

            before do
              stub(folder).link
              stub(roster).add
            end

            describe 'the link and the row' do
              before do
                mock(folder).link([['fig', 'fig ⑂ feat']]).ordered
                mock(roster).add('doms', 'fig ⑂ feat', row).ordered
                stub(Terminal).puts
              end

              it('links to the parent, then adds the row') { sut.call }
            end

            describe 'the print' do
              before { mock(Terminal).puts('made: fig ⑂ feat') }

              it('prints the made fork with no icon') { sut.call }
            end
          end

          context 'when the name is there already' do
            let(:doms) { { 'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat' } } }

            before do
              dont_allow(folder).link
              dont_allow(roster).add
              mock(Terminal).puts('fig ⑂ feat is there already')
              mock(Terminal).exit(1) { raise SystemExit }
            end

            it('says that it is there') { status }
          end

          context 'with no roster given' do
            let(:doms) { {} }
            let(:sut) { described_class.new('fig ⑂ feat', registry, folder) }
            let(:default) { Object.new }

            before do
              stub(folder).link
              stub(default).add
              stub(Terminal).puts
              mock(Roster).new { default }
            end

            it('takes the default roster') { sut.call }
          end
        end
      end
    end
  end
end
