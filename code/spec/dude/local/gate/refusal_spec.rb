require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/refusal'

describe Dude::Local::Gate::Refusal do
  let(:sut) { described_class.new(own, target) }
  let(:own) { '/fixture/silo/CLAUDE.local.local.md' }
  let(:target) { '/fixture/kent/CLAUDE.local.md' }

  describe '#text' do
    it 'names the own local and the dude that owns the target' do
      expect(sut.text).to eq(
        "Blocked: you can only write your own local: #{own}. " \
          "Send the line to the dude that owns #{target}."
      )
    end

    context 'when no own local resolves' do
      let(:own) { nil }

      it 'says no local resolved and names the dude that owns the target' do
        expect(sut.text).to eq(
          'Blocked: no local resolved for this session. ' \
            "Send the line to the dude that owns #{target}."
        )
      end
    end
  end
end
