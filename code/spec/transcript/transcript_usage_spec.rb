require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/transcript_usage'

describe Dude::Transcript::TranscriptUsage do
  let(:sut) { described_class.new }
  let(:result) { sut.parse(line) }
  let(:usage) { { 'input_tokens' => 100, 'output_tokens' => 50 } }
  let(:epoch) { Time.iso8601('2025-10-06T10:30:45Z').to_i }

  let(:fixture_line) do
    '{"timestamp":"2025-10-06T10:30:45Z",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  let(:no_usage) do
    '{"timestamp":"2025-10-06T10:30:45Z",' \
    '"message":{"id":"msg-1","model":"claude-opus-5"}}'
  end

  let(:invalid_json) { 'not json' }

  describe '#parse' do
    context 'with usage' do
      let(:line) { fixture_line }

      it('gives id') { expect(result[:id]).to eq('msg-1') }
      it('gives model') { expect(result[:model]).to eq('claude-opus-5') }
      it('gives usage') { expect(result[:usage]).to eq(usage) }
      it('gives epoch from timestamp') { expect(result[:epoch]).to eql(epoch) }
    end

    context 'with a timestamp that is not ISO 8601' do
      let(:spaced) { '2025-10-06 10:30:45Z' }
      let(:line) { fixture_line.sub('2025-10-06T10:30:45Z', spaced) }

      it('raises') { expect { result }.to raise_error(ArgumentError) }
    end

    context 'with a line cut short' do
      let(:line) { fixture_line[0, 60] }

      it('nil') { expect(result).to be_nil }
    end

    context 'without message.usage' do
      let(:line) { no_usage }

      it('nil') { expect(result).to be_nil }
    end

    context 'with invalid JSON' do
      let(:line) { invalid_json }

      it('nil') { expect(result).to be_nil }
    end
  end
end
