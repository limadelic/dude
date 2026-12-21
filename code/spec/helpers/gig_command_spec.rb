require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/gig_command'

describe Dude::Helpers::GigCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[solos gig] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'wren' => { 'type' => 'solo' },
      'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' },
      'lark' => { 'type' => 'solo' },
      'oak' => { 'type' => 'core' },
      'benito' => { 'type' => 'idol' }
    }
  end
  let(:names) { roster.keys }
  let(:texts) do
    {
      'wren' => 'tends the wren yard', 'lark' => 'sings alone',
      'oak' => 'runs the oak core', 'benito' => 'walks the dogs'
    }
  end

  before do
    stub(registry).roster { roster }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).silo_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Field).new do |path, key|
      Struct.new(:text).new(key == 'gig' ? texts[path] : nil)
    end
  end

  describe '#call' do
    it 'prints the gig line of each solo of a set' do
      expect { sut.call }.to output(
        "wren  tends the wren yard\nlark  sings alone\n"
      ).to_stdout
    end

    context 'when a fork of a solo is named alone' do
      let(:words) { %w[silo wren ⑂ sprig gig] }
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints the gig line of its solo' do
        expect { sut.call }.to output("wren  tends the wren yard\n").to_stdout
      end
    end

    context 'when only a core and an idol are in the set' do
      let(:names) { %w[oak benito] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
