require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/checks/eli_check'

describe Dude::Dudes::Checks::EliCheck do
  include RR::DSL

  let(:roster) { { 'moth.gnat' => { 'dom' => 'moth', 'type' => 'solo' } } }
  let(:blocks) { [['🦋 moth', [['moth.gnat', '  moth.gnat']]]] }
  let(:locals) { Object.new }
  let(:eli) { Object.new }
  let(:sut) { described_class.new(blocks, roster, locals, eli) }
  let(:path) { '/fixture/moth/CLAUDE.local.md' }
  let(:lines) do
    ['🦋 moth', '  moth.gnat', '    eli: boom', '1 of 1 fail']
  end

  before do
    stub(locals).of('moth.gnat') { path }
    stub(eli).check(['local', 'gig', path]) { ['eli: boom'] }
  end

  it('shows the error for that dude') { expect(sut.lines).to eq(lines) }

  it('fails') { expect(sut.failed?).to be(true) }
end
