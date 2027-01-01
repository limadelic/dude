require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/commands/acts/crew'

module Dude
  module Interface
    module Commands
      module Acts
        describe Crew do
          let(:sut) { described_class.new(:old, kit) }
          let(:kit) { Object.new }
          let(:family) { Object.new }
          let(:walter) { Dudes::Moves::MoveTarget.new('walter', 'w2', nil) }
          let(:crew) { [walter] }

          before { stub(kit).aside(:old) { aside } }

          shared_examples 'a dude of the roster' do |rows|
            before do
              mock(Dudes::Moves::MvNames).rename([walter], 'sage', rows, {})
              mock(Dudes::Moves::Family).new('plum', rows) { family }
              mock(family).move(walter)
              sut.takeover
            end

            it 'gets its new name and moves with the forks that it has there' do
              sut.rename(crew, 'sage', {}).then { sut.move(crew, 'plum') }
            end
          end

          describe 'a live walter with the name of a removed one' do
            let(:aside) { [%w[walter walter1]] }

            before do
              mock(kit).takeover(:old)
              mock(kit).registry { :new }
            end

            it_behaves_like 'a dude of the roster', :new
          end

          describe 'a walter alone' do
            let(:aside) { [] }

            before { dont_allow(kit).takeover }

            it_behaves_like 'a dude of the roster', :old
          end
        end
      end
    end
  end
end
