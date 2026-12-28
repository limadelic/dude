require_relative '../../spec_helper'
require 'dude/bar'

describe Dude::Bar::Session do
  include RR::DSL

  let(:targets) { Object.new }
  let(:registry) { Object.new }
  let(:sut) { described_class.new(env: env_vars, targets: targets) }

  context 'in a session' do
    let(:env_vars) { { 'CLAUDE_CODE_SESSION_ID' => 'sid' } }

    before { dont_allow(targets).new }

    it('has its id') { expect(sut.id).to eq 'sid' }
    it('is this session') { expect(sut.who).to eq 'this session' }
  end

  context 'in a plain shell' do
    let(:env_vars) { {} }
    let(:found) { Object.new }
    let(:dudes) { %w[dude lark].map { target(_1) } }

    def target(name)
      Dude::Helpers::Target::MoveTarget.new(name, "#{name}-sid", nil)
    end

    it('is dude') { expect(sut.who).to eq 'dude' }

    context 'with the id of a name' do
      before do
        mock(Dude::Helpers::Registry).loaded { registry }
        mock(targets)
          .new([Dude::Filters::NAMED, 'lark'], registry, takeover: false) do
            found
          end
        stub(found).call { [target('lark')] }
      end

      it('has the id of lark') { expect(sut.of('lark')).to eq 'lark-sid' }
    end

    context 'with a look for dude that takes no removed one over' do
      before do
        dont_allow(Dude::Dudes::Aside).takeover
        mock(Dude::Helpers::Registry).loaded { registry }
        mock(targets)
          .new(%w[@ dude], registry, takeover: false) { found }
        stub(found).call { dudes }
      end

      it('has the id of dude, not of lark') { expect(sut.id).to eq 'dude-sid' }

      context 'when there is none' do
        let(:dudes) { [] }

        it('has no id') { expect(sut.id).to be_nil }
      end
    end

    context 'with the default targets' do
      let(:sut) { described_class.new(env: {}) }

      before do
        mock(Dude::Helpers::Registry).loaded { registry }
        mock(Dude::Helpers::Target::Targets)
          .new(%w[@ dude], registry, takeover: false) { found }
        stub(found).call { dudes }
      end

      it('has the id of dude') { expect(sut.id).to eq 'dude-sid' }
    end

    context 'with the default env' do
      let(:sut) { described_class.new(targets: targets) }

      before do
        mock(env)['CLAUDE_CODE_SESSION_ID'] { 'sid' }
        dont_allow(targets).new
      end

      it('is this session') { expect(sut.who).to eq 'this session' }
    end
  end
end
