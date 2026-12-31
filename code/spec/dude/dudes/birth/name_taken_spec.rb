require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/name_taken'

module Dude
  module Dudes
    module Birth
      describe NameTaken do
        let(:sut) { described_class.new(name, registry, live, parked) }
        let(:name) { 'wren' }
        let(:registry) { Object.new }
        let(:roster) { {} }
        let(:removed) { [] }
        let(:live) { [] }
        let(:parked) { Object.new }

        before do
          stub(registry).roster { roster }
          stub(registry).removed { removed }
          stub(parked).read { {} }
        end

        describe '#call' do
          it('is false when nothing has the name') do
            expect(sut.call).to be(false)
          end

          context 'when another name is in the roster' do
            let(:roster) { { 'otter' => { 'id' => 'o1' } } }

            it('is false') { expect(sut.call).to be(false) }
          end

          context 'when the roster has the name' do
            let(:roster) { { 'wren' => { 'id' => 'w1' } } }

            it('is true') { expect(sut.call).to be(true) }
          end

          context 'when a fork of the name is in the roster' do
            let(:name) { 'wren ⑂ dew' }
            let(:roster) { { 'wren ⑂ dew' => { 'id' => 'x1' } } }

            it('is true') { expect(sut.call).to be(true) }
          end

          context 'when a removed dude has the name' do
            let(:removed) { ['wren'] }

            it('is false') { expect(sut.call).to be(false) }
          end

          context 'when a removed fork of another suffix is there' do
            let(:name) { 'wren ⑂ dew' }
            let(:removed) { ['wren ⑂ gone'] }

            it('is false') { expect(sut.call).to be(false) }
          end

          context 'when a live session has the name' do
            let(:live) { [{ 'name' => 'wren', 'sessionId' => 'w1' }] }

            it('is true') { expect(sut.call).to be(true) }
          end

          context 'when the parked rows have the name' do
            before { stub(parked).read { { 'wren' => { 'id' => 'w1' } } } }

            it('is true') { expect(sut.call).to be(true) }
          end

          context 'when a live row has no name' do
            let(:live) do
              [{ 'id' => 'h1', 'name' => nil, 'sessionId' => 'h1' }]
            end

            it('is false') { expect(sut.call).to be(false) }
          end

          context 'when only another case of the name is in the roster' do
            let(:name) { 'WREN' }
            let(:roster) { { 'wren' => { 'id' => 'w1' } } }

            it('is false, so mv stays exact') { expect(sut.call).to be(false) }
          end
        end

        describe '#stored' do
          context 'when the roster holds another case of the name' do
            let(:name) { 'WREN' }
            let(:roster) { { 'wren' => { 'id' => 'w1' } } }

            it('is the stored name') { expect(sut.stored).to eq('wren') }
          end

          context 'when another case of the name is a live row' do
            let(:name) { 'Wren' }
            let(:live) { [{ 'name' => 'wren', 'sessionId' => 'w1' }] }

            it('is the stored name') { expect(sut.stored).to eq('wren') }
          end

          context 'when a nameless live row is there' do
            let(:name) { 'Wren' }
            let(:live) do
              [{ 'id' => 'h1', 'name' => nil, 'sessionId' => 'h1' }]
            end

            it('is nil') { expect(sut.stored).to be_nil }
          end

          context 'when the exact name is in the roster' do
            let(:roster) { { 'wren' => { 'id' => 'w1' } } }

            it('is nil') { expect(sut.stored).to be_nil }
          end

          context 'when two names are there and only the twin is taken' do
            let(:name) { 'OTTER' }
            let(:roster) { { 'reed' => {} } }
            let(:removed) { ['plum', 'Otter'] }

            it 'is the twin, not the first name' do
              expect(sut.stored).to eq('Otter')
            end
          end

          context 'when a free name is given' do
            let(:roster) { { 'otter' => { 'id' => 'o1' } } }

            it('is nil') { expect(sut.stored).to be_nil }
          end
        end
      end
    end
  end
end

module Dude
  module Dudes
    module Birth
      describe NameTaken, 'with the default parked list' do
        let(:sut) { described_class.new('wren', registry, []) }
        let(:registry) { Object.new }
        let(:fallback) { Object.new }

        before do
          stub(registry).roster { {} }
          stub(registry).removed { [] }
          mock(Sleep::Parked).new.with_no_args { fallback }
          stub(fallback).read { { 'wren' => { 'id' => 'w1' } } }
        end

        it('is true') { expect(sut.call).to be(true) }
      end
    end
  end
end
