require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/acts/kit'
require_relative '../../../../../lib/dude/dudes/claude'

module Dude
  module Helpers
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
            mock(Dom::Jobs::Sort).new('plum') { job }
            mock(job).call { :done }
          end

          it('runs the sort') { expect(sut.sort('plum')).to eq(:done) }
        end

        describe '#store' do
          before { mock(Dom::Store).new(:rows) { :store } }

          it('is the store of the roster') do
            expect(sut.store(:rows)).to eq(:store)
          end
        end

        describe '#takeover' do
          before do
            mock(Dudes::Aside).takeover(:rows, ['wren']) { :done }
          end

          it('sets the names aside') do
            expect(sut.takeover(:rows)).to eq(:done)
          end
        end

        describe '#aside' do
          before { mock(Dudes::Aside).plan(:rows, ['wren']) { [:plan] } }

          it('plans for the words') { expect(sut.aside(:rows)).to eq([:plan]) }
        end

        describe '#rename' do
          let(:rename) { sut.rename([:wren], 'pine', :rows) }

          before do
            mock(Dudes::Moves::MvNames)
              .rename([:wren], 'pine', :rows) { :done }
          end

          it('renames the dude') { expect(rename).to eq(:done) }
        end

        describe '#free!' do
          let(:free) { sut.free!([:wren], 'pine', :rows) }

          before do
            mock(Dudes::Moves::Rename).new([:wren], 'pine', :rows) { job }
            mock(job).check { :done }
          end

          it('checks the rename') { expect(free).to eq(:done) }
        end

        describe '#family' do
          before { mock(Family).new('plum', :rows) { :family } }

          it('is of the dom') do
            expect(sut.family('plum', :rows)).to eq(:family)
          end
        end

        describe '#dudes' do
          before do
            mock(Target::Targets).new(['wren'], :rows, takeover: false) { job }
            mock(job).call { [:wren] }
          end

          it('sets nothing aside') { expect(sut.dudes(:rows)).to eq([:wren]) }
        end

        describe '#registry' do
          before do
            mock(Transcript::DudeRegistry).new { job }
            mock(job).load
          end

          it('is loaded') { expect(sut.registry).to be(job) }
        end
      end
    end
  end
end
