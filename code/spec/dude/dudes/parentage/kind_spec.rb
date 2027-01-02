require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/parentage'
require_relative '../../../examples/parentage_roster'

module Dude
  module Dudes
    describe Parentage do
      include_context 'with the roster of the dudes'

      let(:sut) { described_class.new(roster) }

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
    end
  end
end
