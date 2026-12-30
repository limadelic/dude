require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/on_command'
require_relative '../../../../examples/usage_examples'

module Dude
  module Interface
    module Commands
      module Power
        describe OnCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[dom fig on] }
          let(:registry) { Object.new }
          let(:switch) { Object.new }

          before do
            stub(SwitchCommand).new(words, registry) { switch }
          end

          describe '#call' do
            before { mock(switch).on }

            it('turns the set on') { sut.call }

            context 'when on is given to a color' do
              let(:words) { %w[dom fig color on] }

              it('turns the set on past a color') { sut.call }
            end
          end
        end
      end
    end
  end
end
