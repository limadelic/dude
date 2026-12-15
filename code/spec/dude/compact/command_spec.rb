require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/command'

describe Dude::Compact::Command do
  include RR::DSL

  let(:sut) { described_class.new(silo, input, local) }
  let(:silo) { 'frumble' }
  let(:local) { nil }
  let(:input) { Object.new }
  let(:hook) { '{"transcript_path":"/proj/zorb.jsonl"}' }
  let(:silo_compact) { Object.new }
  let(:session) { Object.new }
  let(:silo_lines) { ['riley: ship the parser'] }
  let(:session_lines) { ['riley: ship the session'] }

  before do
    stub(Dude::Compact::Silo).new(silo, local) { silo_compact }
    stub(silo_compact).call { silo_lines }
    stub(Dude::Compact::Session).new(hook, local) { session }
    stub(session).call { session_lines }
  end

  describe '#call' do
    it 'returns the compact of the silo' do
      expect(sut.call).to eq(silo_lines)
    end

    context 'when a local is given' do
      let(:local) { '/zorb/local.md' }

      before do
        stub(Dude::Compact::Silo).new(silo, local) { silo_compact }
      end

      it 'returns the compact of the silo with that local' do
        expect(sut.call).to eq(silo_lines)
      end
    end

    context 'when no silo is given' do
      let(:silo) { nil }

      before do
        stub(input).read { hook }
      end

      it 'returns the compact of the calling session' do
        expect(sut.call).to eq(session_lines)
      end
    end

    context 'when a silo is given' do
      before do
        dont_allow(input).read
      end

      it 'never reads the hook input' do
        sut.call
      end
    end
  end
end
