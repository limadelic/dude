require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/line_command'
require_relative '../../../lib/dude/helpers/notes/gig_command'

describe Dude::Helpers::Notes::LineCommand do
  include RR::DSL

  let(:sut_class) { Dude::Helpers::Notes::GigCommand }
  let(:sut) { sut_class.new(words, registry) }
  let(:words) { %w[ls gig] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:parentage) { Object.new }
  let(:names) { ['wren', 'wren ⑂ sprig', 'lark', 'oak'] }
  let(:lines) { "wren  tends the yard\nlark  sings alone\n" }
  let(:texts) do
    {
      'wren.md' => 'tends the yard', 'lark.md' => 'sings alone',
      'oak.md' => 'runs the core'
    }
  end

  before do
    stub(registry).parentage { parentage }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(parentage).origin('wren') { 'wren' }
    stub(parentage).origin('wren ⑂ sprig') { 'wren' }
    stub(parentage).origin('lark') { 'lark' }
    stub(parentage).origin('oak') { 'oak' }
    stub(parentage).kind('wren') { 'solo' }
    stub(parentage).kind('lark') { 'solo' }
    stub(parentage).kind('oak') { 'core' }
    stub(Dude::Local::Resolver).path_of('wren') { 'wren.md' }
    stub(Dude::Local::Resolver).path_of('lark') { 'lark.md' }
    stub(Dude::Local::Resolver).path_of('oak') { 'oak.md' }
    stub(Dude::Local::Resolver).parent_path('wren') { 'parent.md' }
    texts.each do |path, text|
      field = Object.new
      stub(Dude::Local::Field).new(path, 'gig') { field }
      stub(field).text { text }
    end
  end

  describe '#call' do
    it 'prints the line of each solo of a set, a fork shows its origin once' do
      expect { sut.call }.to output(lines).to_stdout
    end

    context 'when a solo and its fork are both named' do
      let(:words) { %w[@ wren ⑂ sprig gig] }
      let(:names) { ['wren', 'wren ⑂ sprig'] }

      it 'prints the origin once' do
        expect { sut.call }.to output("wren  tends the yard\n").to_stdout
      end
    end

    context 'when a fork is named alone' do
      let(:words) { %w[@ wren ⑂ sprig gig] }
      let(:names) { ['wren ⑂ sprig'] }
      let(:texts) { { 'parent.md' => 'tends the yard' } }

      it 'prints the line of its origin' do
        expect { sut.call }.to output("wren  tends the yard\n").to_stdout
      end
    end

    context 'when only a fork is in the set, unnamed' do
      let(:names) { ['wren ⑂ sprig'] }

      it 'prints nothing for a fork alone, unnamed' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when only a core is in the set' do
      let(:names) { ['oak'] }

      it 'prints nothing for a core alone' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the owner has no text' do
      let(:names) { ['lark'] }
      let(:texts) { { 'lark.md' => nil } }

      it 'prints nothing for an owner with no text' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
