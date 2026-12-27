require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/transcript_usage'

describe Dude::Transcript::TranscriptUsage do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:result) { sut.parse(line) }
  let(:usage) { { 'input_tokens' => 100, 'output_tokens' => 50 } }
  let(:epoch) { Time.iso8601('2025-10-06T10:30:45Z').to_i }

  let(:fixture_line) do
    '{"timestamp":"2025-10-06T10:30:45Z","sessionId":"sess-123",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  let(:no_usage) do
    '{"timestamp":"2025-10-06T10:30:45Z","sessionId":"sess-123",' \
    '"message":{"id":"msg-1","model":"claude-opus-5"}}'
  end

  let(:invalid_json) { 'not json' }

  let(:no_timestamp) do
    '{"sessionId":"sess-123",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  let(:bad_time) do
    '{"timestamp":"not-a-timestamp","sessionId":"sess-123",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  let(:numeric_line) do
    '{"timestamp":1759746645,"sessionId":"sess-123",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  let(:space_time) do
    '{"timestamp":"2025-10-06 10:30:45Z","sessionId":"sess-123",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  let(:no_session) do
    '{"timestamp":"2025-10-06T10:30:45Z",' \
    '"message":{"id":"msg-1","model":"claude-opus-5",' \
    '"usage":{"input_tokens":100,"output_tokens":50}}}'
  end

  describe '#parse' do
    context 'with usage' do
      let(:line) { fixture_line }

      it('gives id') { expect(result[:id]).to eq('msg-1') }
      it('gives model') { expect(result[:model]).to eq('claude-opus-5') }
      it('gives usage') { expect(result[:usage]).to eq(usage) }
      it('gives epoch from timestamp') { expect(result[:epoch]).to eql(epoch) }
      it('gives session') { expect(result[:session]).to eq('sess-123') }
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

    context 'without timestamp' do
      let(:line) { no_timestamp }

      it('nil') { expect(result).to be_nil }
    end

    context 'with bad timestamp' do
      let(:line) { bad_time }

      it('nil') { expect(result).to be_nil }
    end

    context 'with numeric timestamp' do
      let(:line) { numeric_line }

      it('nil') { expect(result).to be_nil }
    end

    context 'with a space in place of the T' do
      let(:line) { space_time }

      it('nil') { expect(result).to be_nil }
    end

    context 'without sessionId' do
      let(:line) { no_session }

      it('no session') { expect(result[:session]).to be_nil }
    end
  end
end
