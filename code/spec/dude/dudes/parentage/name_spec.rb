require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/parentage'
require_relative '../../../examples/parentage_roster'

module Dude
  module Dudes
    describe Parentage do
      include_context 'with the roster of the dudes'

      let(:sut) { described_class.new(roster) }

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
