require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/checks/eli_check'

module Dude
  module Dudes
    module Checks
      describe EliCheck do
        let(:roster) do
          { 'moth.gnat' => { 'dom' => 'moth', 'type' => 'solo' } }
        end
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
    end
  end
end
