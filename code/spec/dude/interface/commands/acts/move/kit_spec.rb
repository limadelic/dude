require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/commands/acts/kit'
require_relative '../../../../../../lib/dude/claude/cli'

module Dude
  module Interface
    module Commands
      module Acts
        describe Kit do
          let(:sut) { described_class.new(['wren']) }
          let(:job) { Object.new }

          describe '#unfork' do
            before do
              mock(Dudes::Moves::Unfork)
                .new('wren', 'pine', 'plum', :rows) { job }
              mock(job).call { :done }
            end

            it 'runs the unfork' do
              expect(sut.unfork('wren', 'pine', 'plum', :rows)).to eq(:done)
            end
          end

          describe '#rehome' do
            before do
              mock(Dudes::Moves::Relocate::Move)
                .new('pine', 'plum', :rows) { job }
              mock(job).call { :done }
            end

            it 'runs the move' do
              expect(sut.rehome('pine', 'plum', :rows)).to eq(:done)
            end
          end

          describe '#sort' do
            before do
              mock(Dudes::Dom::Jobs::Sort).new('plum') { job }
              mock(job).call { :done }
            end

            it('runs the sort') { expect(sut.sort('plum')).to eq(:done) }
          end

          describe '#takeover' do
            before do
              mock(Dudes::Moves::Aside).takeover(:rows, ['wren']) { :done }
            end

            it('sets the names aside') do
              expect(sut.takeover(:rows)).to eq(:done)
            end
          end

          describe '#label' do
            let(:reader) { Object.new }

            before do
              mock(Dudes::Roster::Reader).new { reader }
              mock(reader).load
              mock(Dudes::Dom::Jobs::Label).new('plum', reader) { job }
              mock(job).call { :done }
            end

            it('reads the label of the dom') do
              expect(sut.label('plum')).to eq(:done)
            end
          end

          describe '#aside' do
            let(:planned) { sut.aside(:rows) }

            before do
              mock(Dudes::Moves::Aside).plan(:rows, ['wren']) { [:plan] }
            end

            it('plans for the words') { expect(planned).to eq([:plan]) }
          end

          describe '#free!' do
            let(:free) { sut.free!([:wren], 'pine', :rows) }

            before do
              mock(Dudes::Moves::Rename).new([:wren], 'pine', :rows) { job }
              mock(job).check { :done }
            end

            it('checks the rename') { expect(free).to eq(:done) }
          end

          describe '#dudes' do
            before do
              mock(Target::Targets)
                .new(['wren'], :rows, takeover: false) { job }
              mock(job).call { [:wren] }
            end

            it('sets nothing aside') { expect(sut.dudes(:rows)).to eq([:wren]) }
          end

          describe '#registry' do
            before do
              mock(Dudes::Roster::Reader).new { job }
              mock(job).load
            end

            it('is loaded') { expect(sut.registry).to be(job) }
          end
        end
      end
    end
  end
end
