require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/parentage'

module Dude
  module Dudes
    describe Parentage do
      let(:sut) { described_class.new(roster) }

      describe '.row' do
        let(:row) { described_class.row('a ⑂ b ⑂ c', 'x') }
        let(:expected) { { 'id' => 'x', 'parent' => 'a', 'fork' => 'b ⑂ c' } }

        it('keeps the whole fork name') { expect(row).to eq(expected) }
      end

      describe '#dom' do
        let(:roster) do
          super().merge(
            'oak' => { 'dom' => 'plum', 'type' => 'core' },
            'oak ⑂ fig' => { 'parent' => 'oak', 'fork' => 'fig' },
            'oak ⑂ elm' => {
              'parent' => 'oak', 'fork' => 'elm', 'dom' => 'elm'
            }
          )
        end

        it('takes the parent dom') do
          expect(sut.dom('oak ⑂ fig')).to eq('plum')
        end
        it('keeps its own dom') { expect(sut.dom('oak ⑂ elm')).to eq('elm') }
        it('gives no dom for an unknown name') do
          expect(sut.dom('zed')).to be_nil
        end

        context 'with the parent in the scratch folder' do
          let(:roster) do
            { 'oak ⑂ fir' => { 'parent' => 'oak', 'fork' => 'fir' } }
          end
          let(:trash) { Object.new }

          before do
            stub(Moves::Trash::Rows).new { trash }
            stub(trash).row('oak') { { 'dom' => 'plum' } }
          end

          it('takes the dom of the parent there') do
            expect(sut.dom('oak ⑂ fir')).to eq('plum')
          end
        end
      end

      let(:roster) do
        {
          'oak' => { 'dom' => 'oak', 'type' => 'core' },
          'oak ⑂ sprout' => {
            'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
          },
          'oak ⑂ bud' => { 'dom' => 'oak', 'parent' => 'oak', 'fork' => 'fig' },
          'oak ⑂ mute' => { 'dom' => 'oak', 'parent' => 'oak' },
          'cedar' => { 'dom' => 'pine', 'type' => 'idol' },
          'cedar ⑂ kid' => {
            'dom' => 'pine', 'parent' => 'cedar', 'fork' => 'kid'
          },
          'pine ⑂ old' => { 'dom' => 'pine', 'type' => 'solo' },
          'cedar.kin' => {
            'dom' => 'pine', 'parent' => 'cedar', 'fork' => 'kin'
          },
          'otter ⑂ feat' => {
            'dom' => 'otter', 'parent' => 'otter', 'fork' => 'feat'
          }
        }
      end

      describe '#fork?' do
        {
          'is true for a roster row with a fork' => ['oak ⑂ sprout', true],
          'is true for a fork with no mark in its name' => ['cedar.kin', true],
          'is false for a roster row without a fork' => ['oak', false],
          'is false for a row with a parent and no fork' =>
            ['oak ⑂ mute', false],
          'is false for a row named with the mark and no fork' =>
            ['pine ⑂ old', false],
          'is false for a live row with the mark and no row' =>
            ['oak ⑂ bloom', false],
          'is false for a live row without the mark' => ['zed', false]
        }.each do |name, (dude, want)|
          it(name) { expect(sut.fork?(dude)).to eq(want) }
        end
      end

      describe '#parent' do
        {
          'gives the parent of a roster fork' => ['oak ⑂ sprout', 'oak'],
          'gives no parent for a live fork with no row' => ['oak ⑂ bloom', nil],
          'gives nothing for a roster core' => ['oak', nil]
        }.each do |name, (dude, want)|
          it(name) { expect(sut.parent(dude)).to eq(want) }
        end
      end

      describe '#row_of' do
        let(:trash) { Object.new }

        before do
          stub(Moves::Trash::Rows).new { trash }
          stub(trash).row('fig') { { 'dom' => 'fig' } }
        end

        it('gives the row of a parent in the roster') do
          expect(sut.row_of('oak')).to eq(roster['oak'])
        end
        it('gives the row of a removed parent from the trash rows') do
          expect(sut.row_of('fig')).to eq({ 'dom' => 'fig' })
        end
      end

      describe '#answering' do
        let(:roster) do
          { 'otter' => {}, 'fig.oak' => {}, 'oak ⑂ feat' => {} }
        end

        {
          'answers by the full name' => ['otter', ['otter']],
          'answers by a role' => ['oak', ['fig.oak']],
          'answers by a fork' => ['feat', ['oak ⑂ feat']],
          'answers to nobody' => ['fig', []]
        }.each do |name, (given, want)|
          it(name) { expect(sut.answering(given)).to eq(want) }
        end
      end

      describe '#answering a name that is also a role' do
        let(:roster) { { 'oak' => {}, 'fig.oak' => {}, 'oak ⑂ feat' => {} } }

        it('answers by the full name alone') do
          expect(sut.answering('oak')).to eq(['oak'])
        end
      end

      describe '#fork_named?' do
        {
          'matches a fork by its full name' =>
            ['oak ⑂ sprout', 'oak ⑂ sprout', true],
          'matches a fork by its fork' => ['oak ⑂ sprout', 'sprout', true],
          'matches a fork by a fork not in its name' =>
            ['oak ⑂ bud', 'fig', true],
          'leaves out a fork by the text after the mark' =>
            ['oak ⑂ bud', 'bud', false],
          'leaves out a fork by a part of its suffix' =>
            ['oak ⑂ sprout', 'sprou', false],
          'leaves out a fork by its parent' => ['oak ⑂ sprout', 'oak', false],
          'leaves out a dude that is not a fork' => ['oak', 'oak', false],
          'leaves out a live fork with no row by its fork' =>
            ['oak ⑂ bloom', 'bloom', false],
          'matches a fork by a glob on its fork' =>
            ['otter ⑂ feat', 'fe*', true],
          'matches a fork by a glob on its full name' =>
            ['otter ⑂ feat', 'ott*', true],
          'leaves out a fork by a glob on neither name' =>
            ['otter ⑂ feat', 'fi*', false],
          'leaves out a dude that is not a fork by a glob' =>
            ['oak', 'o*', false]
        }.each do |name, (dude, given, want)|
          it(name) { expect(sut.fork_named?(dude, given)).to eq(want) }
        end
      end

      describe '#origin' do
        let(:roster) do
          super().merge(
            'pine.cedar' => { 'dom' => 'pine', 'type' => 'idol' },
            'pine.cedar ⑂ bud' => {
              'dom' => 'pine', 'parent' => 'pine.cedar', 'fork' => 'bud'
            },
            'kin.cedar' => { 'dom' => 'pine', 'type' => 'core' }
          )
        end

        {
          'gives a dotted core its own name' => ['kin.cedar', 'kin.cedar'],
          'gives the dude itself' => ['oak', 'oak'],
          'gives the core of a fork of a core' => ['oak ⑂ sprout', 'oak'],
          'gives the idol of a dom clone' => ['pine.cedar', 'cedar'],
          'gives the idol of a fork of a dom clone' =>
            ['pine.cedar ⑂ bud', 'cedar'],
          'gives the parent of a fork with a dotted name' =>
            ['cedar.kin', 'cedar']
        }.each do |name, (dude, want)|
          it(name) { expect(sut.origin(dude)).to eq(want) }
        end

        context 'with a dom clone whose core is not an idol' do
          let(:clone) { 'pine.cedar' }
          let(:roster) do
            {
              'pine.cedar' => { 'dom' => 'pine', 'type' => 'idol' },
              'cedar' => { 'dom' => 'pine', 'type' => 'core' }
            }
          end

          it('keeps the clone name') { expect(sut.origin(clone)).to eq(clone) }
        end

        context 'with a dom clone whose name has two dots' do
          let(:clone) { 'pine.cedar.x' }
          let(:idol) { 'cedar.x' }
          let(:roster) do
            {
              'pine.cedar.x' => { 'dom' => 'pine', 'type' => 'idol' },
              'cedar.x' => { 'dom' => 'pine', 'type' => 'idol' }
            }
          end

          it('gives the idol') { expect(sut.origin(clone)).to eq(idol) }
        end
      end

      describe '#kind' do
        {
          'gives the type of a dude' => ['cedar', 'idol'],
          'gives the type of the parent for a roster fork' =>
            ['cedar ⑂ kid', 'idol'],
          'gives no kind for a live fork with no row' => ['oak ⑂ bloom', nil],
          'gives nothing for a fork whose parent is not in the roster' =>
            ['zed ⑂ x', nil]
        }.each do |name, (dude, want)|
          it(name) { expect(sut.kind(dude)).to eq(want) }
        end
      end

      describe '#local_word' do
        let(:roster) do
          super().merge(
            'lark' => { 'dom' => 'lark', 'type' => 'solo' },
            'rook' => { 'dom' => 'rook', 'type' => 'don' },
            'wren' => { 'dom' => 'wren', 'type' => 'drone' }
          )
        end

        {
          'gives nothing for a don' => ['rook', nil],
          'gives nothing for an unknown type' => ['wren', nil],
          'gives role for the own local of an idol' => ['cedar', 'role'],
          'gives role for the own local of a core' => ['oak', 'role'],
          'gives gig for the own local of a solo' => ['lark', 'gig'],
          'gives nothing for the local of a fork' => ['oak ⑂ sprout', nil],
          'gives nothing for the local of a dom clone' => ['pine.cedar', nil]
        }.each do |name, (dude, want)|
          it(name) { expect(sut.local_word(dude)).to eq(want) }
        end
      end

      describe '#named?' do
        let(:roster) do
          super().merge(
            'pine.kent' => { 'dom' => 'pine', 'type' => 'idol' },
            'pine.kent ⑂ mint' => {
              'dom' => 'pine', 'parent' => 'pine.kent', 'fork' => 'mint'
            },
            'pine.dash' => { 'dom' => 'pine', 'type' => 'idol' },
            'pine.dash ⑂ spark' => {
              'dom' => 'pine', 'parent' => 'pine.dash', 'fork' => 'spark'
            },
            'pine.oak' => { 'dom' => 'pine', 'type' => 'core' },
            'benito' => { 'dom' => 'benito', 'type' => 'idol' },
            'elita.benito' => { 'dom' => 'elita', 'type' => 'idol' },
            'elita.benito ⑂ sprout' => {
              'dom' => 'elita', 'parent' => 'elita.benito', 'fork' => 'sprout'
            }
          )
        end

        {
          'matches an idol by its full name' =>
            ['benito', 'benito', false, true],
          'leaves out a dom clone of an idol' =>
            ['elita.benito', 'benito', false, false],
          'leaves out a core by its role' => ['pine.oak', 'oak', false, false],
          'matches a core by its full name' =>
            ['pine.oak', 'pine.oak', false, true],
          'matches a dude by its full name' =>
            ['pine.kent', 'pine.kent', false, true],
          'matches a dude by its role' => ['pine.kent', 'kent', false, true],
          'leaves out a dude with another role' =>
            ['pine.dash', 'kent', false, false],
          'leaves out a partial role' => ['pine.kent', 'ken', false, false],
          'leaves out a fork when forks are not asked' =>
            ['pine.kent ⑂ mint', 'kent', false, false],
          'matches a fork by the role of its parent' =>
            ['pine.kent ⑂ mint', 'kent', true, true],
          'matches a fork by the full name of its parent' =>
            ['pine.kent ⑂ mint', 'pine.kent', true, true],
          'leaves out a fork of another role' =>
            ['pine.dash ⑂ spark', 'kent', true, false],
          'leaves out a dude that is not a fork when forks are asked' =>
            ['pine.kent', 'kent', true, false],
          'leaves out a live fork with no row by its parent' =>
            ['oak ⑂ bloom', 'oak', true, false],
          'matches a clone fork by its idol full name' =>
            ['elita.benito ⑂ sprout', 'benito', true, true]
        }.each do |name, (dude, given, forks, want)|
          it(name) { expect(sut.named?(dude, given, forks)).to eq(want) }
        end
      end
    end
  end
end
