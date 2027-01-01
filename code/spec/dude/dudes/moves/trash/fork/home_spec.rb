require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/home'

module Dude
  module Dudes
    module Moves
      describe Trash::Fork::Home do
        let(:sut) { described_class.new('otter ⑂ kit', registry) }
        let(:registry) { Object.new }
        let(:rows) { Object.new }
        let(:home) { '/fig/.claude/dudes/otter' }
        let(:local) { "#{home}/CLAUDE.local.kit.md" }
        let(:placed) { '/fig/.claude/dudes/otter/CLAUDE.local.kit.md' }

        before do
          stub(registry).roster { {} }
          stub(registry).doms { {} }
          stub(registry).load
          stub(registry).all_doms { {} }
          stub(Trash::Rows).new { rows }
          stub(rows).row('otter') { nil }
          stub(Files).exist?(anything) { false }
        end

        describe '#source' do
          let(:got) { sut.source }

          context 'when the parent is only in the trash' do
            let(:want) { home }

            before do
              stub(rows).row('otter') { { 'home' => home } }
              stub(Files).exist?(local) { true }
            end

            it('finds the local in the trash home') { expect(got).to eq(want) }
          end

          context 'when the row has no home and the dom has the local' do
            let(:want) { home }

            before do
              stub(registry).roster { { 'otter' => { 'dom' => 'fig' } } }
              stub(registry).doms { { 'fig' => { 'path' => '/fig' } } }
              stub(Files).exist?(placed) { true }
            end

            it('finds the local in the dom place') { expect(got).to eq(want) }
          end

          context 'when the parent is a don and the dom path has the local' do
            let(:want) { '/fig' }

            before do
              stub(registry).roster { { 'otter' => { 'dom' => 'fig' } } }
              stub(registry).doms do
                { 'fig' => { 'path' => '/fig', 'don' => 'otter' } }
              end
              stub(Files).exist?('/fig/CLAUDE.local.kit.md') { true }
            end

            it('finds the local in the dom path') { expect(got).to eq(want) }
          end

          context 'when the parent has no row' do
            let(:got) { [sut.source, sut.target] }
            let(:want) { [nil, nil] }

            it('has no folder') { expect(got).to eq(want) }
          end
        end

        describe '#target' do
          context 'when no folder has a local' do
            before { stub(rows).row('otter') { { 'home' => home } } }

            it('is the first folder') { expect(sut.target).to eq(home) }
          end
        end
      end
    end
  end
end
