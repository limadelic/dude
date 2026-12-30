require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/log/entry'

module Dude
  module Usage
    module Log
      describe Entry do
        let(:sut) { described_class.new }
        let(:result) { sut.parse(line) }
        let(:usage) { { 'input_tokens' => 100, 'output_tokens' => 50 } }
        let(:epoch) { 1_759_746_645 }

        let(:fixture_line) do
          '{"timestamp":"2025-10-06T10:30:45Z",' \
      '"message":{"id":"msg-1","model":"claude-opus-5",' \
      '"usage":{"input_tokens":100,"output_tokens":50}}}'
        end

        let(:no_usage) do
          '{"timestamp":"2025-10-06T10:30:45Z",' \
      '"message":{"id":"msg-1","model":"claude-opus-5"}}'
        end

        let(:no_timestamp) do
          '{"message":{"id":"msg-1","model":"claude-opus-5",' \
      '"usage":{"input_tokens":100,"output_tokens":50}}}'
        end

        let(:wrong_time) do
          '{"timestamp":"not-a-timestamp",' \
      '"message":{"id":"msg-1","model":"claude-opus-5",' \
      '"usage":{"input_tokens":100,"output_tokens":50}}}'
        end

        let(:invalid_json) { 'not json' }

        describe '#parse' do
          context 'with usage' do
            let(:line) { fixture_line }

            it('gives id') { expect(result[:id]).to eq('msg-1') }
            it('gives model') { expect(result[:model]).to eq('claude-opus-5') }
            it('gives usage') { expect(result[:usage]).to eq(usage) }
            it('gives epoch from timestamp') do
              expect(result[:epoch]).to eql(epoch)
            end
          end

          context 'with a line cut short' do
            let(:line) { fixture_line[0, 60] }

            it('gives nil for a line cut short') { expect(result).to be_nil }
          end

          context 'without message.usage' do
            let(:line) { no_usage }

            it('gives nil without message.usage') { expect(result).to be_nil }
          end

          context 'with invalid JSON' do
            let(:line) { invalid_json }

            it('gives nil for invalid JSON') { expect(result).to be_nil }
          end

          context 'without a timestamp' do
            let(:line) { no_timestamp }

            it('gives nil without a timestamp') { expect(result).to be_nil }
          end

          context 'with a bad timestamp' do
            let(:line) { wrong_time }

            it('gives nil for a bad timestamp') { expect(result).to be_nil }
          end
        end
      end
    end
  end
end
