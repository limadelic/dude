require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/role_command'

describe Dude::Helpers::Notes::RoleCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[idols role] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'benito' => { 'type' => 'idol' },
      'oak' => { 'type' => 'core' },
      'lark' => { 'type' => 'solo' }
    }
  end
  let(:names) { roster.keys }
  let(:texts) do
    {
      'benito' => 'walks the dogs', 'oak' => 'runs the oak core',
      'lark' => 'sings alone'
    }
  end

  before do
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Field).new do |path, key|
      Struct.new(:text).new(key == 'role' ? texts[path] : nil)
    end
  end

  describe '#call' do
    it 'prints the role line of an idol and a core' do
      expect { sut.call }.to output(
        "benito  walks the dogs\noak  runs the oak core\n"
      ).to_stdout
    end

    context 'when only a solo is in the set' do
      let(:names) { ['lark'] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
