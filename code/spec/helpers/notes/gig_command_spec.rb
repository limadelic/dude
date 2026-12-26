require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/gig_command'

describe Dude::Helpers::Notes::GigCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[solos gig] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:roster) do
    { 'wren' => { 'type' => 'solo' }, 'oak' => { 'type' => 'core' } }
  end
  let(:names) { roster.keys }
  let(:texts) do
    { 'wren' => 'tends the wren yard', 'oak' => 'runs the oak core' }
  end

  before do
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(Dude::Local::Resolver).new { |input, _| Struct.new(:path).new(input['name']) }
    stub(Dude::Local::Field).new do |path, key|
      Struct.new(:text).new(key == 'gig' ? texts[path] : nil)
    end
  end

  describe '#call' do
    it 'prints the gig line of a solo' do
      expect { sut.call }.to output("wren  tends the wren yard\n").to_stdout
    end

    context 'when only a core is in the set' do
      let(:names) { ['oak'] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
