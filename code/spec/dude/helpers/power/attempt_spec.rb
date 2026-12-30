require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/power/attempt'

module Dude
  module Helpers
    module Power
      describe Attempt do
        let(:line) { 'otter has no session' }

        describe '.call' do
          context 'when the block runs' do
            let(:result) { described_class.call('otter') { nil } }

            it('returns true') { expect(result).to eq true }
          end

          context 'when the block fails' do
            let(:result) do
              described_class.call('otter') do
                raise Claude::Failure::Failed, 'no room'
              end
            end

            before do
              mock($stdout).puts('otter: no room')
            end

            it('prints the failure and returns false') do
              expect(result).to eq false
            end
          end
        end

        describe '.found' do
          context 'when the dude is found' do
            let(:result) { described_class.found('otter', 'p1') }

            it('returns true') { expect(result).to eq true }
          end

          context 'when the dude is not found' do
            let(:result) { described_class.found('otter', nil) }

            before { mock($stdout).puts(line) }

            it('prints no session and returns false') do
              expect(result).to eq false
            end
          end
        end

        describe '.no_session' do
          let(:result) { described_class.no_session('otter') }

          before { mock($stdout).puts(line) }

          it('prints no session and returns false') do
            expect(result).to eq false
          end
        end
      end
    end
  end
end
