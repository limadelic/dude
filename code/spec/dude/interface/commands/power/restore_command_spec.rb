require_relative '../../../../spec_helper'
require_relative(
  '../../../../../lib/dude/interface/commands/power/restore_command'
)
require_relative '../../../../examples/usage_examples'

module Dude
  module Interface
    module Commands
      module Power
        describe RestoreCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[@ otter -rm] }
          let(:registry) { Object.new }
          let(:restore) { Object.new }

          before do
            stub(Restore).new(words, registry) { restore }
          end

          describe '#call' do
            context 'when the dudes are named' do
              before { mock(restore).call }

              it 'brings the dudes back' do
                sut.call
              end
            end
          end
        end
      end
    end
  end
end

module Dude
  module Interface
    module Commands
      module Power
        describe RestoreCommand, 'when the set is everybody' do
          let(:sut) { described_class.new(%w[-rm ls], Object.new) }

          before { dont_allow(Restore).new }

          it 'refuses it before it brings anything back' do
            expect { sut.call }.to raise_error(SystemExit)
          end
        end
      end
    end
  end
end
