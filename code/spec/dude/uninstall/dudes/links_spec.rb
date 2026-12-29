require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

module Dude
  class Uninstall
    class Dudes
      describe Links do
        let(:sut) { described_class.new(dom, roster) }
        let(:dom) { Object.new }
        let(:roster) { Object.new }
        let(:plan) { Object.new }
        let(:stop) { nil }
        let(:notes) { sut.run(%w[ann bob]) }

        before do
          stub(plan).leaving { %w[fig oak] }
          stub(plan).notes { ['kept'] }
          mock(dom).plan.ordered { plan }
          mock(roster).stop(%w[ann bob], %w[fig oak]).ordered { stop }
        end

        context 'when the roster stops it' do
          let(:stop) { ['roster'] }

          it('moves nothing') { expect(notes).to eq(%w[kept roster]) }
        end

        context 'with an empty stop from the roster' do
          let(:stop) { [] }

          it('still moves nothing') { expect(notes).to eq(['kept']) }
        end

        context 'when nothing stops it' do
          before do
            mock(dom).move(plan).ordered { [['stuck'], %w[oak oak]] }
            mock(roster).run(%w[ann bob], ['fig']).ordered { ['cut'] }
          end

          it 'moves the links, then cuts only what went' do
            expect(notes).to eq(%w[kept stuck cut])
          end
        end
      end
    end
  end
end
