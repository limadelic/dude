require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/aside/plan'

module Dude
  module Dudes
    module Moves
      describe Aside::Plan do
        let(:plan) { described_class.new(registry, kit).call(words) }
        let(:registry) { Object.new }
        let(:kit) { Object.new }
        let(:words) { %w[dude] }
        let(:rows) do
          {
            'dude' => { 'id' => 'd1' },
            'dude1' => { 'id' => 'd2' }
          }
        end
        let(:live) { [{ 'name' => 'dude', 'sessionId' => 'x9' }] }

        before do
          stub(registry).removed_rows { rows }
          stub(registry).removed { [] }
          stub(kit).live { live }
          stub(kit).taken? { |name, jobs| jobs.any? { _1['name'] == name } }
        end

        describe '#call' do
          it('gives the first number') { expect(plan).to eq([%w[dude dude1]]) }

          context 'when only his own session has the name' do
            before { live.first['sessionId'] = 'd1' }

            it('is empty') { expect(plan).to eq([]) }
          end

          context 'when a live dude holds the first number' do
            before { live << { 'name' => 'dude1', 'sessionId' => 'x8' } }

            it('gives the next one') { expect(plan).to eq([%w[dude dude2]]) }

            context 'when the words name both' do
              let(:words) { %w[dude dude1] }
              let(:both) { [%w[dude dude2], %w[dude1 dude3]] }

              it('gives each its own number') { expect(plan).to eq(both) }
            end
          end
        end
      end
    end
  end
end
