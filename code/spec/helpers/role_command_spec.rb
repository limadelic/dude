require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/role_command'

describe Dude::Helpers::RoleCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[idols role] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'benito' => { 'type' => 'idol' },
      'rec.benito' => { 'dom' => 'rec', 'type' => 'idol' },
      'rec.benito ⑂ pup' => { 'parent' => 'rec.benito', 'fork' => 'pup' },
      'fig.finch' => { 'type' => 'idol' },
      'fig.dash' => { 'type' => 'idol' },
      'lark' => { 'type' => 'solo' }
    }
  end
  let(:names) { roster.keys }
  let(:texts) do
    {
      'benito' => 'walks the dogs', 'fig.finch' => 'keeps the nest',
      'lark' => 'sings alone'
    }
  end

  before do
    stub(registry).roster { roster }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).silo_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Field).new { |path, _| Struct.new(:text).new(texts[path]) }
  end

  describe '#call' do
    it 'prints the role line of each idol of a set' do
      expect { sut.call }.to output(
        "benito  walks the dogs\nfig.finch  keeps the nest\n"
      ).to_stdout
    end

    context 'when a dom clone is named alone' do
      let(:words) { %w[silo rec.benito role] }
      let(:names) { ['rec.benito'] }

      it 'prints the role line of its idol' do
        expect { sut.call }.to output("benito  walks the dogs\n").to_stdout
      end
    end

    context 'when a fork of a dom clone is named alone' do
      let(:words) { %w[silo rec.benito ⑂ pup role] }
      let(:names) { ['rec.benito ⑂ pup'] }

      it 'prints the role line of the idol of the clone' do
        expect { sut.call }.to output("benito  walks the dogs\n").to_stdout
      end
    end

    context 'when only forks of a core are in the set' do
      let(:roster) do
        super().merge(
          'oak' => { 'type' => 'core' },
          'oak ⑂ sprout' => { 'parent' => 'oak', 'fork' => 'sprout' }
        )
      end
      let(:names) { ['oak ⑂ sprout'] }
      let(:texts) { super().merge('oak' => 'runs the oak core') }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
