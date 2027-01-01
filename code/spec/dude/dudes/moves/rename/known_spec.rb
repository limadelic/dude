require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/known'

module Dude
  module Dudes
    module Moves
      describe Rename::Known do
        let(:sut) { described_class.new(registry) }
        let(:registry) { Object.new }
        let(:retired) { Object.new }
        let(:source) { Object.new }
        let(:lookup) { Object.new }
        let(:check) { Object.new }
        let(:dew) { { 'name' => 'dew', 'sessionId' => 'd9' } }
        let(:rest) { [dew] }
        let(:rows) { { 'otter' => { 'id' => 'o1' } } }
        let(:live) do
          [
            { 'name' => 'otter', 'sessionId' => 'o9' },
            dew
          ]
        end

        let(:parked) { Object.new }
        let(:parked_rows) { {} }

        before do
          stub(registry).retired { retired }
          stub(Claude::Agents).new { source }
          stub(Sleep::Parked).new { parked }
          stub(parked).read { parked_rows }
        end

        describe 'the reads' do
          before do
            mock(retired).known_rows { rows }
            mock(source).rows('--all') { live }
          end

          it('has the known rows and the live rows, read once each') do
            expect([sut.rows, sut.live]).to eq([rows, live])
          end
        end

        describe 'the stubbed reads, not counted' do
          before do
            stub(retired).known_rows { rows }
            stub(source).rows('--all') { live }
          end

          describe '#id' do
            before { mock(Lookup).new(live) { lookup } }

            context 'when the row is removed' do
              let(:row) { { 'id' => 'f1', 'removed' => true } }
              let(:rows) { { 'fern' => row } }

              before { mock(lookup).id('fern', row) { 'f1' } }

              it('is the lookup id of the removed row') do
                expect(sut.id('fern')).to eq('f1')
              end
            end

            context 'when the dude is live' do
              let(:rows) { { 'wren' => { 'id' => 'w1' } } }

              before { mock(lookup).id('wren', { 'id' => 'w1' }) { 'w9' } }

              it('is the live lookup id') do
                expect(sut.id('wren')).to eq('w9')
              end
            end

            context 'when the name has no row' do
              before { mock(lookup).id('fern', {}) { 'f9' } }

              it('is the lookup id, no row') do
                expect(sut.id('fern')).to eq('f9')
              end
            end
          end

          describe '#taken?' do
            before do
              stub(Lookup).new(live) { lookup }
              stub(lookup).id('otter', { 'id' => 'o1' }) { 'o9' }
              mock(Birth::NameTaken).new('wren', registry, rest) { check }
              stub(registry).removed { [] }
            end

            context 'when the name is removed' do
              before do
                stub(registry).removed { ['wren'] }
                mock(check).call { false }
              end

              it('is true') { expect(sut.taken?('wren', 'otter')).to be true }
            end

            context 'when the name is in use' do
              before { mock(check).call { true } }

              it('is true') { expect(sut.taken?('wren', 'otter')).to be true }
            end

            context 'when the name is free' do
              before { mock(check).call { false } }

              it('is false') do
                expect(sut.taken?('wren', 'otter')).to be false
              end
            end
          end

          describe '#taken? with a parked row under the new name' do
            before do
              stub(Lookup).new(live) { lookup }
              stub(lookup).id('otter', { 'id' => 'o1' }) { 'o9' }
              stub(Birth::NameTaken).new('wren', registry, rest) { check }
              stub(registry).removed { [] }
            end

            context 'when the row is of the dude' do
              let(:parked_rows) { { 'wren' => { 'id' => 'o9' } } }

              before { dont_allow(check).call }

              it('is false') do
                expect(sut.taken?('wren', 'otter')).to be false
              end
            end

            context 'when the row is of another id' do
              let(:parked_rows) { { 'wren' => { 'id' => 'x1' } } }

              before { mock(check).call { true } }

              it('is true') do
                expect(sut.taken?('wren', 'otter')).to be true
              end
            end

            context 'when there is no row and no id' do
              before do
                stub(lookup).id('otter', { 'id' => 'o1' }) { nil }
                stub(Birth::NameTaken).new('wren', registry, live) { check }
                mock(check).call { true }
              end

              it('is true') do
                expect(sut.taken?('wren', 'otter')).to be true
              end
            end
          end

          describe '#taken? of the own live fork under its new name' do
            let(:fork) { { 'name' => 'wren ⑂ dew', 'sessionId' => 'd1' } }
            let(:live) { [fork, dew] }

            before do
              stub(Lookup).new(live) { lookup }
              stub(lookup).id('otter ⑂ dew', {}) { 'd1' }
              stub(Birth::NameTaken).new('wren ⑂ dew', registry, rest) { check }
              stub(check).call { false }
              stub(registry).removed { [] }
            end

            it('is false') do
              expect(sut.taken?('wren ⑂ dew', 'otter ⑂ dew')).to be false
            end
          end
        end
      end
    end
  end
end
