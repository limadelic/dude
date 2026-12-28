require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/role_command'

describe Dude::Helpers::Notes::RoleCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[idols role] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:parentage) { Object.new }
  let(:names) { %w[benito oak lark] }
  let(:texts) do
    {
      'benito.md' => 'walks the dogs', 'oak.md' => 'runs the oak core',
      'lark.md' => 'sings alone'
    }
  end

  before do
    stub(registry).parentage { parentage }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(parentage).origin('benito') { 'benito' }
    stub(parentage).origin('oak') { 'oak' }
    stub(parentage).origin('lark') { 'lark' }
    stub(parentage).kind('benito') { 'idol' }
    stub(parentage).kind('oak') { 'core' }
    stub(parentage).kind('lark') { 'solo' }
    stub(Dude::Local::Resolver).path_of('benito') { 'benito.md' }
    stub(Dude::Local::Resolver).path_of('oak') { 'oak.md' }
    stub(Dude::Local::Resolver).path_of('lark') { 'lark.md' }
    texts.each do |path, text|
      field = Object.new
      stub(Dude::Local::Field).new(path, 'role') { field }
      stub(field).text { text }
    end
  end

  describe '#call' do
    context 'with an idol and a core' do
      before do
        mock(terminal).puts('benito  walks the dogs').ordered
        mock(terminal).puts('oak  runs the oak core').ordered
      end

      it('prints the role line of an idol and a core') { sut.call }
    end

    context 'when only a solo is in the set' do
      let(:names) { ['lark'] }

      before { dont_allow(terminal).puts }

      it('prints nothing for a solo alone') { sut.call }
    end
  end
end
