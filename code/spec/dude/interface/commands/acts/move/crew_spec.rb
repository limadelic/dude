require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/commands/acts/crew'
require_relative '../../../../../../lib/dude/terminal'

module Dude
  module Interface
    module Commands
      module Acts
        describe Crew do
          let(:sut) { described_class.new(:old, kit) }
          let(:kit) { Object.new }
          let(:family) { Object.new }
          let(:store) { Object.new }
          let(:wren) { Dudes::Moves::MoveTarget.new('wren', 'w1', 'fig') }
          let(:dew) { Dudes::Moves::MoveTarget.new('dew', 'd1', 'fig') }
          let(:pine) { Dudes::Moves::MoveTarget.new('pine', 'w1', 'fig') }

          before do
            stub(Dudes::Moves::Family).new('plum', :old) { family }
            stub(Dudes::Dom::Store).new(:old) { store }
          end

          describe '#known?' do
            context 'when it is the roster store' do
              let(:known) { sut.known?('plum') }

              before do
                mock(Dudes::Dom::Store).new(:old) { store }
                stub(store).known?('plum') { true }
              end

              it('is the roster store') { expect(known).to be(true) }
            end

            context 'when the dom is known' do
              before { mock(store).known?('plum') { true } }

              it('is true') { expect(sut.known?('plum')).to be(true) }
            end

            context 'when the dom is not known' do
              before { mock(store).known?('plum') { false } }

              it('is false') { expect(sut.known?('plum')).to be(false) }
            end
          end

          describe '#open!' do
            before { mock(store).open!('plum') }

            it('opens the dom') { sut.open!('plum') }
          end

          describe '#dudes' do
            let(:dudes) { sut.dudes }

            before { mock(kit).dudes(:old) { [wren] } }

            it('gives the dudes of the words') { expect(dudes).to eq([wren]) }
          end

          describe '#move' do
            context 'when one dude moves' do
              before do
                mock(family).move(wren) { true }
                mock(kit).sort('plum')
              end

              it('sorts the dom after one dude') { sut.move([wren], 'plum') }
            end

            context 'when the set is empty' do
              before { dont_allow(kit).sort }

              it('sorts nothing') { sut.move([], 'plum') }
            end

            context 'when the dude is in the dom already' do
              before do
                mock(family).move(wren) { nil }
                dont_allow(kit).sort
              end

              it('sorts nothing') { sut.move([wren], 'plum') }
            end
          end

          describe(
            '#move',
            'when the dudes are in another dom'
          ) do
            before do
              mock(family).move(wren) { true }.ordered
              mock(family).move(dew) { true }.ordered
              mock(kit).sort('plum').ordered
            end

            it(
              'moves each dude in the order of the list, sorts the dom once'
            ) do
              sut.move([wren, dew], 'plum')
            end
          end

          describe '#label' do
            before { mock(kit).label('plum') }

            it('reads the label of the dom') { sut.label('plum') }
          end

          describe '#free!' do
            let(:clash) { { class: Refusal, message: text, status: 1 } }
            let(:text) { 'wren1 is there already' }
            let(:error) { raise_error(an_object_having_attributes(clash)) }
            let(:aside) { [%w[wren wren1]] }

            before do
              dont_allow(Terminal).puts
              stub(kit).aside(:old) { aside }
              mock(kit).free!([wren], 'wren1', :old)
              dont_allow(kit).takeover
              dont_allow(Dudes::Moves::MvNames).rename
              dont_allow(kit).unfork
              dont_allow(kit).rehome
              dont_allow(kit).sort
              dont_allow(family).move
            end

            it(
              'refuses the name that the takeover gives, with no print or write'
            ) do
              expect { sut.free!([wren], 'wren1') }.to error
            end

            context 'when the name is free' do
              let(:aside) { [] }

              it('passes') do
                expect { sut.free!([wren], 'wren1') }.not_to raise_error
              end
            end
          end

          describe '#rename' do
            before do
              dont_allow(Terminal).puts
              mock(Dudes::Moves::MvNames).rename(
                [wren], 'pine', :old, {}
              ) { :done }
              mock(kit).sort('fig')
            end

            it('prints nothing') { sut.rename([wren], 'pine', {}) }
          end

          describe '#check' do
            before do
              mock(family).check(wren).ordered
              mock(family).check(dew).ordered
            end

            it('checks each dude') { sut.check([wren, dew], 'plum') }
          end

          describe '#fork?' do
            let(:registry) { Object.new }
            let(:parentage) { Object.new }
            let(:sut) { described_class.new(registry, kit) }

            before do
              stub(registry).roster { :roster }
              mock(Dudes::Parentage).new(:roster) { parentage }
              stub(parentage).fork?('wren') { true }
            end

            it('is true for a fork') { expect(sut.fork?(wren)).to be(true) }
          end

          describe '#unfork' do
            let(:home) { sut.unfork(wren, 'pine', 'plum') }

            before do
              mock(kit).unfork('wren', 'pine', 'plum', :old) { '/plum/pine' }
            end

            it('gives the new home') { expect(home).to eq('/plum/pine') }
          end

          describe '#rehome' do
            before do
              mock(kit).registry { :new }.ordered
              mock(kit).rehome('pine', 'plum', :new).ordered
            end

            it(
              'gives the new name and reads the roster after the rename'
            ) do
              expect(sut.rehome(wren, 'pine', 'plum')).to eq(pine)
            end

            context 'when it moves after the rename' do
              before do
                mock(Dudes::Moves::Family).new('plum', :new) { family }
                mock(family).move(pine)
              end

              it 'moves the new name with the new roster' do
                sut.move([sut.rehome(wren, 'pine', 'plum')], 'plum')
              end
            end
          end
        end
      end
    end
  end
end
