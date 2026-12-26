require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/checks/eli_check'
require 'eli'

describe Dude::Dudes::Checks::EliCheck do
  include RR::DSL

  let(:path) { '/fixture/moth/CLAUDE.local.md' }
  let(:roster) { { 'moth.gnat' => { 'dom' => 'moth', 'type' => 'solo' } } }
  let(:blocks) { [['🦋 moth', [['moth.gnat', '  moth.gnat']]]] }
  let(:agents) { Object.new }
  let(:sut) { described_class.new(blocks, roster, agents) }

  before do
    stub(agents).rows('--all') { [] }
    stub(Dude::Local::Resolver).new(anything, anything) do
      Struct.new(:path).new(path)
    end
    stub(File).exist?(path) { true }
    stub(::Eli::CLI).new(anything) { raise 'boom' }
  end

  it 'shows the error for that dude and fails' do
    expect(sut.lines).to eq(
      ['🦋 moth', '  moth.gnat', '    eli: boom', '1 of 1 fail']
    )
    expect(sut.failed?).to be(true)
  end
end
