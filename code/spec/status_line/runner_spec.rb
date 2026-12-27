require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'
require_relative '../examples/fresh_usage_cache'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'made-up home'

  describe 'context bar rendering' do
    log_dir = Dir.mktmpdir('log')
    let(:sut) { described_class.new(input.to_json) }
    let(:env_window) { nil }

    before do
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      stub(ENV).[] do |key|
        key == 'CLAUDE_CODE_AUTO_COMPACT_WINDOW' ? env_window : ENV[key]
      end
    end

    context 'with token counts' do
      let(:env_window) { '200000' }

      let(:input) do
        {
          'session_id' => 'sid',
          'context_window' => {
            'total_input_tokens' => 124000,
            'total_output_tokens' => 0,
            'context_window_size' => 1000000,
            'used_percentage' => 12
          }
        }
      end

      let(:sut) { described_class.new(input.to_json) }

      let(:log) { File.join(log_dir, 'session.jsonl') }

      before do
        input['transcript_path'] = log
        line = { message: { usage: { input_tokens: 50_100 } } }
        File.write(log, "#{JSON.generate(line)}\n")
      end

      it 'renders 3 base blocks and 4 total blocks from tokens (74%)' do
        output = capture_output { sut.run }
        bar_match = strip(output)[/🧠 ([█▓░]+)/, 1]

        expect(bar_match.count('█')).to eq(3)
        expect(bar_match.count('▓')).to eq(4)
      end
    end

    context 'with fallback used_percentage' do
      let(:input) do
        {
          'context_window' => {
            'used_percentage' => 9
          }
        }
      end

      it 'renders 1 base block and no total block (9%, min-fill)' do
        output = capture_output { sut.run }
        bar_match = strip(output)[/🧠 ([█▓░]+)/, 1]

        expect(bar_match.count('█')).to eq(1)
        expect(bar_match.count('▓')).to eq(0)
      end
    end

    context 'with no context_window' do
      let(:input) { {} }

      it 'renders 0 filled blocks (0%)' do
        output = capture_output { sut.run }
        bar_match = strip(output)[/🧠 ([▓░]+)/, 1]

        expect(bar_match.count('▓')).to eq(0)
      end
    end

    context 'with zero context_window_size' do
      let(:input) do
        {
          'context_window' => {
            'total_input_tokens' => 0,
            'total_output_tokens' => 0,
            'context_window_size' => 0,
            'used_percentage' => 9
          }
        }
      end

      it 'renders 1 base block, no total from fallback (9%, min-fill)' do
        output = capture_output { sut.run }
        bar_match = strip(output)[/🧠 ([█▓░]+)/, 1]

        expect(bar_match.count('█')).to eq(1)
        expect(bar_match.count('▓')).to eq(0)
      end
    end
  end

  describe 'rate limit rendering' do
    let(:sut) { described_class.new(input.to_json) }

    context 'without rate_limits key (Enterprise)' do
      let(:output) { capture_output { sut.run } }
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
          'model' => { 'id' => 'claude-opus-4-8' }
        }
      end

      before do
        stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      end

      it 'still renders context bar' do
        output = capture_output { sut.run }

        expect(output).to include('█')
        expect(output).to include('🧠')
        expect(output).to include('🎭')
      end

      it('shows no sun or moon') { expect(output).not_to match(/🌞|🌛/) }
    end
  end

  describe 'no band rendering' do
    let(:sut) do
      described_class.new(input.to_json)
    end
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 41 },
        'model' => { 'id' => 'claude-opus-4-8' },
        'rate_limits' => {
          'five_hour' => {
            'used_percentage' => 41,
            'resets_at' => (Time.now.to_i + 3600)
          },
          'seven_day' => {
            'used_percentage' => 4,
            'resets_at' => (Time.now.to_i + 86400 * 3)
          }
        }
      }
    end

    before do
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      stub(Dude::Pomo::Pomo).new { instance_double(Dude::Pomo::Pomo, to_s: nil) }
      stub(Dude::Transcript::Tally::CacheStore).new { cache_store }
      stub(cache_store).load { cache }
      stub(cache).session_ids { [] }
      stub(Dude::Transcript::DudeRegistry).new { registry }
      stub(registry).load
      stub(registry).roster { {} }
      stub(Dude::Transcript::CurrentDude).new { current_dude }
      stub(Dude::Transcript::DudeUsage).new { dude_usage }
      stub(current_dude).call { nil }
    end

    let(:cache_store) { instance_double(Dude::Transcript::Tally::CacheStore) }
    let(:cache) { instance_double(Dude::Transcript::Tally::Cache) }
    let(:registry) { instance_double(Dude::Transcript::DudeRegistry) }
    let(:current_dude) { instance_double(Dude::Transcript::CurrentDude) }
    let(:dude_usage) { instance_double(Dude::Transcript::DudeUsage) }

    it 'renders rate limits without background band on sun emoji' do
      output = capture_output { sut.run }
      colors = Dude::StatusLine::Format::COLORS
      expected_output = (
        "#{colors[:yellow]}🧠 ████░░░░░#{colors[:reset]} " \
        "#{colors[:green]}🌞 ████░░░░░#{colors[:reset]} " \
        "#{colors[:green]}🌛 █░░░░░░░░#{colors[:reset]} 🎭\n"
      )

      expect(output).to eq(expected_output)
    end
  end
end
