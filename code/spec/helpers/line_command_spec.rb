require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/line_command'

describe Dude::Helpers::LineCommand do
  include RR::DSL

  let(:sut) { sut_class.new(words, registry) }
  let(:sut_class) do
    Class.new(described_class) do
      const_set(:KEY, 'note')
      const_set(:KINDS, %w[solo])
    end
  end
  let(:words) { %w[ls note] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'wren' => { 'type' => 'solo' },
      'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' },
      'lark' => { 'type' => 'solo' },
      'oak' => { 'type' => 'core' }
    }
  end
  let(:names) { roster.keys }
  let(:notes) do
    {
      'wren' => 'tends the yard', 'lark' => 'sings alone',
      'oak' => 'runs the core'
    }
  end

  before do
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Field).new do |path, key|
      Struct.new(:text).new(key == 'note' ? notes[path] : nil)
    end
  end

  describe '#call' do
    it 'prints the line of each solo of a set, a fork shows its origin once' do
      expect { sut.call }.to output(
        "wren  tends the yard\nlark  sings alone\n"
      ).to_stdout
    end

    context 'when a fork is named alone' do
      let(:words) { %w[@ wren ⑂ sprig note] }
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints the line of its origin' do
        expect { sut.call }.to output("wren  tends the yard\n").to_stdout
      end
    end

    context 'when the parent of a kept fork is removed' do
      let(:roster) do
        { 'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' } }
      end
      let(:all) { roster.merge('wren' => { 'type' => 'solo' }) }
      let(:words) { %w[@ wren ⑂ sprig note] }
      let(:names) { ['wren ⑂ sprig'] }

      before { stub(registry).parentage { Dude::Dudes::Parentage.new(all) } }

      it 'prints the line of its origin' do
        expect { sut.call }.to output("wren  tends the yard\n").to_stdout
      end
    end

    context 'when only a fork is in the set, unnamed' do
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when only a core is in the set' do
      let(:names) { ['oak'] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the owner has no text' do
      let(:names) { ['lark'] }
      let(:notes) { { 'lark' => nil } }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
