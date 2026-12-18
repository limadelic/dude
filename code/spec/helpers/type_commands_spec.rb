require_relative '../spec_helper'
require 'thor'
require_relative '../../lib/dude/helpers/type_commands'

describe Dude::Helpers::TypeCommands do
  include RR::DSL

  let(:sut) { described_class.new(%w[fork core]) }
  let(:thor) { Class.new(Thor) }
  let(:silo_list) { Object.new }

  before do
    stub(Dude::Silo::List).new { silo_list }
  end

  it 'defines a plural command for each type' do
    sut.define_on(thor)

    expect(thor.commands.keys).to include('forks', 'cores')
  end

  it 'prints the list of its type' do
    stub(silo_list).call('zeta') { 'beta' }
    described_class.new(%w[zeta]).define_on(thor)

    expect { thor.new.zetas }.to output("beta\n").to_stdout
  end

  context 'when a type is named don' do
    before do
      thor.desc 'dons', 'explicit'
      thor.define_method('dons') { puts 'explicit' }
    end

    it 'keeps the explicit dons command' do
      described_class.new(%w[don]).define_on(thor)

      expect(thor.commands['dons'].description).to eq('explicit')
    end
  end

  context 'when the plural is already a command' do
    before do
      thor.desc 'cores', 'hand written'
      thor.define_method('cores') { puts 'hand' }
    end

    it 'keeps the existing command' do
      described_class.new(%w[core]).define_on(thor)

      expect(thor.commands['cores'].description).to eq('hand written')
    end
  end
end
