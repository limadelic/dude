require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/parentage'
require_relative '../../../examples/parentage_roster'

module Dude
  module Dudes
    describe Parentage do
      include_context 'with the roster of the dudes'

      let(:sut) { described_class.new(roster) }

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
    end
  end
end
