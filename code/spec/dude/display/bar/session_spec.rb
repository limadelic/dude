require_relative '../../../spec_helper'
require 'dude/display/bar'

describe Dude::Display::Bar::Session do
  include RR::DSL

  let(:targets) { Object.new }
  let(:sut) { described_class.new(env: env, targets: targets) }

  context 'in a session' do
    let(:env) { { 'CLAUDE_CODE_SESSION_ID' => 'sid' } }

    before { dont_allow(targets).new }

    it('has its id') { expect(sut.id).to eq 'sid' }
    it('is this session') { expect(sut.who).to eq 'this session' }
  end

  context 'in a plain shell' do
    let(:env) { {} }
    let(:found) { Object.new }
    let(:dudes) { [Dude::Helpers::MoveTarget.new('dude', 'dude-sid', nil)] }

    it('is dude') { expect(sut.who).to eq 'dude' }

    context 'with a look for dude that takes no removed one over' do
      before do
        mock(targets)
          .new(%w[@ dude], anything, takeover: false) { found }
        stub(found).call { dudes }
      end

      it('has the id of dude') { expect(sut.id).to eq 'dude-sid' }

      context 'when there is none' do
        let(:dudes) { [] }

        it('has no id') { expect(sut.id).to be_nil }
      end
    end
  end
end
