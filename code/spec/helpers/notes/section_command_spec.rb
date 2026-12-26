require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/section_command'

describe Dude::Helpers::Notes::SectionCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[ls todo] }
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
  let(:jobs) { [] }
  let(:sections) do
    {
      ['wren', 'todo'] => ["- water\n"],
      ['wren ⑂ sprig', 'todo'] => ["- call\n"],
      ['oak', 'todo'] => ["- rake\n"]
    }
  end

  before do
    stub(Dude::Job::Reader).new { Struct.new(:call).new(jobs) }
    stub(registry).roster { roster }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Body).new { |path, verb| Struct.new(:lines).new(sections.fetch([path, verb], [])) }
  end

  describe '#call' do
    it 'prints the name and the section lines of each dude with a section' do
      expect { sut.call }.to output(
        "wren\n- water\nwren ⑂ sprig\n- call\noak\n- rake\n"
      ).to_stdout
    end

    context 'when a fork is named alone' do
      let(:words) { %w[@ wren ⑂ sprig todo] }
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints the name and the section lines of the fork itself' do
        expect { sut.call }.to output("wren ⑂ sprig\n- call\n").to_stdout
      end
    end

    context 'when the named dude has a color' do
      let(:words) { %w[@ wren todo] }
      let(:names) { ['wren'] }
      let(:roster) { { 'wren' => { 'type' => 'solo', 'id' => 'sid' } } }
      let(:jobs) { [{ sessionId: 'sid', color: 'green' }] }

      it 'paints the name line in the color of that dude' do
        expect { sut.call }.to output(
          "\e[30;42mwren\e[0m\n- water\n"
        ).to_stdout
      end
    end

    context 'when a named fork has a color' do
      let(:words) { %w[@ wren ⑂ sprig todo] }
      let(:names) { ['wren ⑂ sprig'] }
      let(:roster) do
        {
          'wren ⑂ sprig' => {
            'parent' => 'wren', 'fork' => 'sprig', 'id' => 'fid'
          }
        }
      end
      let(:jobs) { [{ sessionId: 'fid', color: 'green' }] }

      it 'paints the name line of the fork in its color' do
        expect { sut.call }.to output(
          "\e[30;42mwren ⑂ sprig\e[0m\n- call\n"
        ).to_stdout
      end
    end

    context 'when the named dude has its color set to default' do
      let(:words) { %w[@ wren todo] }
      let(:names) { ['wren'] }
      let(:roster) { { 'wren' => { 'type' => 'solo', 'id' => 'sid' } } }
      let(:jobs) { [{ sessionId: 'sid', color: 'default' }] }

      it 'prints the name line plain, with no escape codes' do
        expect { sut.call }.to output("wren\n- water\n").to_stdout
      end
    end

    context 'when the verb is rules' do
      let(:words) { %w[ls rules] }
      let(:names) { ['wren'] }
      let(:sections) { { ['wren', 'rules'] => ["- rule\n"] } }

      it 'prints the lines of the rules section' do
        expect { sut.call }.to output("wren\n- rule\n").to_stdout
      end
    end

    context 'when the dude has no section lines' do
      let(:names) { ['wren'] }
      let(:sections) { { ['wren', 'todo'] => [] } }

      it 'says so in one line' do
        expect { sut.call }.to output("no todos\n").to_stdout
      end
    end
  end
end
