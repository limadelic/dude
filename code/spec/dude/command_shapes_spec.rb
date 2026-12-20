require_relative '../spec_helper'
require_relative '../../lib/dude/command_shapes'
require_relative '../../lib/dude/silo/paint'

describe Dude::CommandShapes do
  let(:sut) { described_class.new(made_up) }
  let(:made_up) do
    {
      'on' => command([[]]),
      'rm' => command([[:numbers]]),
      'color' => command([[Dude::Silo::Paint::COLOR]]),
      'mv' => command([['dom', :name, 'fork', :name], ['dom', :name], [:name]]),
      'new' => command(
        [
          ['solo', :name, 'color', Dude::Silo::Paint::COLOR], ['solo', :name],
          ['fork', :name], ['dom', :name, :name], ['dom', :name]
        ]
      )
    }
  end

  def command(shapes) = Module.new { const_set(:SHAPES, shapes) }

  describe '#command_at' do
    [
      ['on', %w[on], ['on', 0]],
      ['rm numbers', %w[rm 1 22], ['rm', 2]],
      ['color', %w[color green], ['color', 1]],
      ['mv dom fork', %w[mv dom fig fork feat], ['mv', 4]],
      ['mv dom', %w[mv dom fig], ['mv', 2]],
      ['mv name', %w[mv fig], ['mv', 1]],
      ['mv name with join', %w[mv fig ⑂ feat], ['mv', 3]],
      ['new solo', %w[new solo robin], ['new', 2]],
      ['new solo with color', %w[new solo robin color orange], ['new', 4]],
      [
        'new solo with join and color', %w[new solo robin ⑂ feat color orange],
        ['new', 6]
      ],
      [
        'new solo with a wrong color', %w[new solo robin color gren], ['new', 2]
      ],
      ['new fork with join', %w[new fork fig ⑂ feat], ['new', 4]],
      ['new dom name name', %w[new dom fig robin], ['new', 3]],
      ['new dom name', %w[new dom fig], ['new', 2]]
    ].each do |text, words, shape|
      context "when the words are #{text}" do
        it 'fits the shape of the command' do
          expect(sut.command_at(words)).to eq(shape)
        end
      end
    end

    context 'when the color is not one of the colors' do
      it 'fits no shape' do
        expect(sut.command_at(%w[color mauve])).to be_nil
      end
    end

    context 'when the numbers are followed by a word' do
      it 'takes only the numbers' do
        expect(sut.command_at(%w[rm 1 x])).to eq(['rm', 1])
      end
    end

    context 'when the word is not in the table' do
      it 'fits no shape' do
        expect(sut.command_at(%w[nobody fig])).to be_nil
      end
    end
  end

  describe '#command?' do
    it 'is true for a word in the table' do
      expect(sut.command?('rm')).to be(true)
    end

    it 'is false for a word that is not in the table' do
      expect(sut.command?('silos')).to be(false)
    end
  end

  describe '#whole_command?' do
    it 'is true when the words are the whole command' do
      expect(sut.whole_command?(%w[rm 1 22])).to be(true)
    end

    it 'is false when a word is left over after the numbers' do
      expect(sut.whole_command?(%w[rm 1 x])).to be(false)
    end

    it 'is false when a word is left over after the name' do
      expect(sut.whole_command?(%w[mv fig extra])).to be(false)
    end

    it 'is false when the first word is no command' do
      expect(sut.whole_command?(%w[nobody fig])).to be_falsey
    end
  end

  describe '#name_size' do
    it 'is three when the name has the join' do
      expect(sut.name_size(%w[robin ⑂ feat])).to eq(3)
    end

    it 'is one when the name has no join' do
      expect(sut.name_size(%w[robin feat])).to eq(1)
    end
  end
end
