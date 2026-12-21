require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/todo_command'

describe Dude::Helpers::TodoCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos todo] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    {
      'wren' => { 'type' => 'solo' },
      'wren ⑂ sprig' => { 'parent' => 'wren', 'fork' => 'sprig' },
      'oak' => { 'type' => 'core' }
    }
  end
  let(:names) { roster.keys }
  let(:todos) do
    {
      'wren' => ["- water\n"], 'wren ⑂ sprig' => ["- call\n"],
      'oak' => ["- rake\n"]
    }
  end

  before do
    stub(registry).roster { roster }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).silo_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Todo).new { |path| Struct.new(:lines).new(todos.fetch(path, [])) }
  end

  describe '#call' do
    it 'prints the name and the todo lines of each silo with a todo' do
      expect { sut.call }.to output(
        "wren\n- water\noak\n- rake\n"
      ).to_stdout
    end

    context 'when a fork is named alone' do
      let(:words) { %w[silo wren ⑂ sprig todo] }
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints the name and the todo lines of the fork itself' do
        expect { sut.call }.to output("wren ⑂ sprig\n- call\n").to_stdout
      end
    end

    context 'when the silo has no todo lines' do
      let(:names) { ['wren'] }
      let(:todos) { { 'wren' => [] } }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
