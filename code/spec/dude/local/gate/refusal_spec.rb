require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/refusal'

module Dude
  module Local
    module Gate
      describe Refusal do
        let(:sut) { described_class.new(own, target) }
        let(:own) { '/fixture/silo/CLAUDE.local.local.md' }
        let(:target) { '/fixture/kent/CLAUDE.local.md' }
        let(:reason) do
          'you can only write your own local: ' \
      '/fixture/silo/CLAUDE.local.local.md'
        end
        let(:named) do
          'Blocked: you can only write your own local: ' \
      '/fixture/silo/CLAUDE.local.local.md. ' \
      'Send the line to the dude that owns /fixture/kent/CLAUDE.local.md.'
        end
        let(:unresolved) do
          'Blocked: no local resolved for this session. ' \
      'Send the line to the dude that owns /fixture/kent/CLAUDE.local.md.'
        end

        describe '#reason' do
          it('gives the own local alone') { expect(sut.reason).to eq(reason) }
        end

        describe '#text' do
          it('names own local and target owner') do
            expect(sut.text).to eq(named)
          end

          context 'when no own local resolves' do
            let(:own) { nil }

            it('says no local resolved') { expect(sut.text).to eq(unresolved) }
          end
        end
      end
    end
  end
end
