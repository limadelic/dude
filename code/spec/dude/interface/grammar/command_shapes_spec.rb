require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/command_shapes'

module Dude
  module Interface
    module Grammar
      describe CommandShapes do
        let(:sut) { described_class.new }

        describe '#command_at' do
          let(:rows) do
            {
              'on' => [%w[on], ['on', 0]],
              'rm numbers' => [%w[rm 1 22], ['rm', 2]],
              'rm number with a letter' => [%w[rm 1x], ['rm', 0]],
              'rm word ending in a digit' => [%w[rm a1], ['rm', 0]],
              'todo rm number zero' => [%w[todo rm 0], ['todo', 1]],
              'todo set number zero' => [%w[todo set 0 words], ['todo', 0]],
              'color' => [%w[color green], ['color', 1]],
              'color that is no color' => [%w[color mauve], ['color', 0]],
              'mv dom fork' => [%w[mv dom fig fork feat], ['mv', 4]],
              'mv dom' => [%w[mv dom fig], ['mv', 2]],
              'mv name' => [%w[mv fig], ['mv', 1]],
              'mv name with join' => [%w[mv fig ⑂ feat], ['mv', 3]],
              'new solo' => [%w[new solo robin], ['new', 2]],
              'new solo with color' =>
                [%w[new solo robin color orange], ['new', 4]],
              'new solo with join and color' =>
                [%w[new solo robin ⑂ feat color orange], ['new', 6]],
              'new solo with a wrong color' =>
                [%w[new solo robin color gren], ['new', 2]],
              'new fork with join' => [%w[new fork fig ⑂ feat], ['new', 4]],
              'new dom name name' => [%w[new dom fig robin], ['new', 3]],
              'new dom name' => [%w[new dom fig], ['new', 2]],
              'rm numbers followed by a word' => [%w[rm 1 x], ['rm', 1]],
              'set with no number' => [%w[todo set], ['todo', 0]],
              'set with a number and no text' => [%w[todo set 1], ['todo', 0]],
              'set with a number and a text' =>
                [%w[todo set 1 two words], ['todo', 4]],
              'word not in the table' => [%w[nobody fig], nil]
            }
          end
          let(:found) do
            rows.transform_values { |words, _| sut.command_at(words) }
          end
          let(:wanted) { rows.transform_values(&:last) }

          it('fits the shape of each row') { expect(found).to eq(wanted) }
        end

        describe '#command?' do
          let(:rows) { { 'rm' => true, 'mv' => true, 'silos' => false } }
          let(:found) { rows.to_h { |word, _| [word, sut.command?(word)] } }

          it('is true only for a table word') { expect(found).to eq(rows) }
        end

        describe '#verbs' do
          let(:verbs) { sut.verbs }

          it('takes shown commands with a shape') do
            expect(verbs).to include('mv')
          end
          it('leaves out list') { expect(verbs).not_to include('list') }
        end

        describe '#whole?' do
          let(:rows) do
            {
              'the words are the whole command' => [%w[rm 1 22], true],
              'a word is left over after the numbers' => [%w[rm 1 x], false],
              'todo set with a blank text' => [['todo', 'set', '1', ''], false],
              'a word is left over after the name' => [%w[mv fig extra], false],
              'the first word is no command' => [%w[nobody fig], nil]
            }
          end
          let(:found) { rows.transform_values { |words, _| sut.whole?(words) } }
          let(:wanted) { rows.transform_values(&:last) }

          it('is true only for a whole command') { expect(found).to eq(wanted) }
        end

        describe '#tail_started?' do
          let(:rows) do
            {
              'the tail follows the shape and does not fit' =>
                [%w[new solo robin color gren], true],
              'the tail follows the shape and a word is left over' =>
                [%w[new solo robin color orange please], true],
              'the word after the shape is not the tail' =>
                [%w[new solo robin please], false],
              'the tail comes from the shape, not the name' =>
                [%w[new solo color color orange], true],
              'the command has no tail' => [%w[on color], false],
              'the word is no command' => [%w[nobody], false]
            }
          end
          let(:found) do
            rows.transform_values { |words, _| sut.tail_started?(words) }
          end
          let(:wanted) { rows.transform_values(&:last) }

          it('is true only when a tail starts') { expect(found).to eq(wanted) }
        end

        describe '#tail_last?' do
          let(:rows) do
            {
              'the rest is the tail of the shape' =>
                [['new', %w[solo robin], %w[color orange]], true],
              'the rest is not the whole tail' =>
                [['new', %w[solo robin], %w[color gren]], false],
              'the command has no tail' => [['rm', %w[1], []], false],
              'the tail comes from the shape, not the name' =>
                [['new', %w[solo color], %w[color orange]], true],
              'the shape already has the tail' =>
                [['new', %w[solo robin color orange], %w[color red]], false]
            }
          end
          let(:found) do
            rows.transform_values { |args, _| sut.tail_last?(*args) }
          end
          let(:wanted) { rows.transform_values(&:last) }

          it('is true only for the whole tail') { expect(found).to eq(wanted) }
        end

        describe '#name_size' do
          let(:rows) do
            {
              'the name has the join' => [%w[robin ⑂ feat], 3],
              'the name has no join' => [%w[robin feat], 1]
            }
          end
          let(:found) do
            rows.transform_values { |words, _| sut.name_size(words) }
          end
          let(:wanted) { rows.transform_values(&:last) }

          it('is three with the join, one without') do
            expect(found).to eq(wanted)
          end
        end
      end
    end
  end
end
