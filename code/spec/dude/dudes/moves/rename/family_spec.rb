require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/family'

module Dude
  module Dudes
    module Moves
      describe Rename::Family do
        let(:family) { described_class.new(name, new_name, rows, live) }
        let(:trash) { Object.new }
        let(:name) { 'otter' }

        before do
          stub(Trash::Rows).new { trash }
          stub(trash).row { nil }
        end
        let(:new_name) { 'wren' }
        let(:rows) do
          {
            'otter' => { 'id' => 'o1', 'home' => '/h/otter' },
            'otter ⑂ dew' => {
              'id' => 'd1', 'parent' => 'otter', 'fork' => 'dew'
            },
            'otter ⑂ heron' => {
              'id' => 'h1',
              'parent' => 'otter',
              'fork' => 'heron',
              'removed' => true
            }
          }
        end
        let(:live) { [{ 'name' => 'otter ⑂ crow', 'sessionId' => 'c1' }] }
        let(:names) do
          {
            'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew',
            'otter ⑂ heron' => 'wren ⑂ heron', 'otter ⑂ crow' => 'wren ⑂ crow'
          }
        end
        let(:lines) do
          [
            'otter is wren now', 'otter ⑂ crow is wren ⑂ crow now',
            'otter ⑂ dew is wren ⑂ dew now',
            'otter ⑂ heron is wren ⑂ heron now'
          ]
        end
        let(:targets) do
          {
            'wren' => 'otter', 'wren ⑂ dew' => 'otter ⑂ dew',
            'wren ⑂ heron' => 'otter ⑂ heron', 'wren ⑂ crow' => 'otter ⑂ crow'
          }
        end

        it 'renames a dude, its removed fork and its live fork with no row' do
          expect(family.names).to eq(names)
        end

        it 'says each move in the order of the names' do
          expect(family.lines).to eq(lines)
        end

        it 'has each new name with its old name as targets' do
          expect(family.targets).to eq(targets)
        end

        it 'is not shared with no clone of the home' do
          expect(family.shared?).to be false
        end

        it 'takes the home of the dude' do
          expect(family.home).to eq('/h/otter')
        end

        context 'with two live forks with no row' do
          let(:live) do
            [{ 'name' => 'otter ⑂ crow' }, { 'name' => 'otter ⑂ owl' }]
          end
          let(:both_names) do
            {
              'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew',
              'otter ⑂ heron' => 'wren ⑂ heron',
              'otter ⑂ crow' => 'wren ⑂ crow',
              'otter ⑂ owl' => 'wren ⑂ owl'
            }
          end

          it 'renames both' do
            expect(family.names).to eq(both_names)
          end
        end

        context 'with a fork alone' do
          let(:name) { 'otter ⑂ dew' }
          let(:live) { [] }

          it 'renames the fork to the new name' do
            expect(family.names).to eq('otter ⑂ dew' => 'wren')
          end

          it 'is shared with the home of its parent' do
            expect(family.shared?).to be true
          end
        end

        context 'with a fork whose name has no mark' do
          let(:rows) { super().merge('otter-dew' => { 'parent' => 'otter' }) }
          let(:unmarked) do
            {
              'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew',
              'otter ⑂ heron' => 'wren ⑂ heron',
              'otter ⑂ crow' => 'wren ⑂ crow',
              'otter-dew' => 'otter-dew'
            }
          end

          it 'keeps its name' do
            expect(family.names).to eq(unmarked)
          end
        end

        context 'with a live sibling that starts the same' do
          let(:rows) { super().merge('otter2' => { 'id' => 'o2' }) }
          let(:live) do
            super() + [{ 'name' => 'otter2', 'sessionId' => 'o2' }]
          end

          it 'leaves it out' do
            expect(family.names).to eq(names)
          end
        end

        context 'with a fork that has no home of its own' do
          let(:name) { 'otter ⑂ dew' }
          let(:rows) do
            super().merge('otter ⑂ dew' => { 'parent' => 'otter' })
          end
          let(:live) { [] }

          it 'takes the home of the parent' do
            expect(family.home).to eq('/h/otter')
          end
        end

        context 'with a fork that has its own home' do
          let(:name) { 'otter ⑂ dew' }
          let(:rows) do
            super().merge(
              'otter ⑂ dew' => {
                'id' => 'd1', 'parent' => 'otter', 'home' => '/h/dew'
              }
            )
          end
          let(:live) { [] }

          it 'takes its own home over the home of the parent' do
            expect(family.home).to eq('/h/dew')
          end
        end

        context 'with a fork of a core in the trash' do
          let(:name) { 'otter ⑂ dew' }
          let(:rows) { { 'otter ⑂ dew' => { 'parent' => 'otter' } } }
          let(:live) { [] }

          before { stub(trash).row('otter') { { 'home' => '/h/otter' } } }

          it 'takes the home of the core' do
            expect(family.home).to eq('/h/otter')
          end
        end

        context 'with a clone of an idol that has the same home' do
          let(:rows) do
            super().merge(
              'pine.kent' => {
                'id' => 'c9',
                'dom' => 'pine',
                'type' => 'idol',
                'home' => '/h/otter'
              }
            )
          end

          it 'is shared' do
            expect(family.shared?).to be true
          end
        end

        context 'with no home in the rows' do
          let(:rows) { super().merge('otter' => { 'id' => 'o1' }) }

          it 'has no home' do
            expect(family.home).to be_nil
          end
        end

        context 'with a name to itself' do
          let(:new_name) { 'otter' }

          it 'has only the name as a target' do
            expect(family.targets).to eq('otter' => 'otter')
          end

          it 'has only the name in its line' do
            expect(family.lines).to eq(['otter is otter now'])
          end
        end

        context 'with a stopped dude that has no id' do
          let(:name) { 'finch' }
          let(:new_name) { 'heron' }
          let(:rows) { { 'finch' => { 'home' => '/h/finch' } } }
          let(:live) { [] }

          it('moves it alone') do
            expect(family.lines).to eq(['finch is heron now'])
          end
        end

        describe '.renamed' do
          let(:renamed) { described_class.method(:renamed) }
          let(:fork) { 'otter ⑂ dew' }

          it('gives the new name to the old one') do
            expect(renamed.call('otter', 'otter', 'wren')).to eq 'wren'
          end

          it('gives the new name to a fork of the old one') do
            expect(renamed.call(fork, 'otter', 'wren')).to eq 'wren ⑂ dew'
          end

          it('keeps a name that is not the old one or a fork of it') do
            expect(renamed.call('otter2', 'otter', 'wren')).to eq 'otter2'
          end
        end
      end
    end
  end
end
