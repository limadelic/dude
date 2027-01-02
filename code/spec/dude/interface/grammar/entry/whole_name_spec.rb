require_relative '../../../../spec_helper'
require 'dude/interface/grammar/entry/whole_name'

module Dude
  module Interface
    module Grammar
      module Entry
        describe WholeName, '.check' do
          let(:registry) { Object.new }
          let(:pool) { ['otter', 'otter ⑂ fig'] }
          let(:known) { [] }
          let(:restorable) { [] }
          let(:args) { ['otter ⑂ nope', 'local'] }
          let(:text) { 'no dude named otter ⑂ nope' }
          let(:checked) { described_class.check(args, registry) }

          before do
            stub(Dudes::Lists::Known).pool { pool }
            stub(registry).known { known }
            stub(registry).restorable { restorable }
            stub(registry).removed_rows { {} }
            stub(registry).trashed_rows { {} }
          end

          def refuse = raise_error(Dudes::NoDude, text)

          it('refuses a fork name no dude has') { expect { checked }.to refuse }

          context 'when the words are not quoted' do
            let(:error) { Dudes::NoDude }
            let(:args) { ['otter', '⑂', 'nope', 'local'] }

            it('refuses it') { expect { checked }.to raise_error(error, text) }
          end

          context 'when the fork is live' do
            let(:args) { ['otter ⑂ fig', 'local'] }

            it('lets it through') { expect { checked }.not_to raise_error }
          end

          context 'when the roster knows the fork' do
            let(:known) { ['otter ⑂ fig'] }
            let(:args) { ['otter ⑂ fig', 'local'] }

            before { dont_allow(Dudes::Lists::Known).pool }

            it('lets it through') { expect(checked).to eq(args) }
          end

          context 'when only claude knows the fork' do
            let(:args) { ['otter ⑂ fig', 'local'] }

            it('lets it through') { expect(checked).to eq(args) }
          end

          context 'when the live fork is not quoted' do
            let(:args) { ['otter', '⑂', 'fig', 'local'] }

            it('lets it through') { expect { checked }.not_to raise_error }
          end

          context 'when the fork is removed' do
            let(:args) { ['otter ⑂ nope', 'on'] }
            let(:restorable) { ['otter ⑂ nope'] }

            it('lets it through') { expect { checked }.not_to raise_error }
          end

          context 'when the first word is a plain name' do
            let(:args) { ['otter', 'look', 'at', 'the', '⑂', 'sign'] }

            it('lets it through') { expect { checked }.not_to raise_error }
          end
        end
      end
    end
  end
end
