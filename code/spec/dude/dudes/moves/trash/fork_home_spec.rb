require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/fork_home'

module Dude
  module Dudes
    module Moves
      describe Trash::ForkHome do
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
          context 'when the parent is only in the trash' do
            before do
              stub(rows).row('otter') { { 'home' => home } }
              stub(Files).exist?(local) { true }
            end

            it('finds the local in the home of the trash') do
              expect(sut.source).to eq(home)
            end
          end

          context 'when the row has no home and the dom has the local' do
            before do
              stub(registry).roster { { 'otter' => { 'dom' => 'fig' } } }
              stub(registry).doms { { 'fig' => { 'path' => '/fig' } } }
              stub(Files).exist?(placed) { true }
            end

            it('finds the local in the place of the dom') do
              expect(sut.source).to eq('/fig/.claude/dudes/otter')
            end
          end

          context 'when the parent is a don and the dom path has the local' do
            before do
              stub(registry).roster { { 'otter' => { 'dom' => 'fig' } } }
              stub(registry).doms do
                { 'fig' => { 'path' => '/fig', 'don' => 'otter' } }
              end
              stub(Files).exist?('/fig/CLAUDE.local.kit.md') { true }
            end

            it('finds the local in the path of the dom') do
              expect(sut.source).to eq('/fig')
            end
          end

          context 'when the parent has no row' do
            it('has no folder') do
              expect([sut.source, sut.target]).to eq([nil, nil])
            end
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
