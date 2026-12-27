require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'
require_relative '../examples/fresh_usage_cache'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'made-up home'

  let(:bars) { Object.new }
  let(:sut) { described_class.new(input.to_json, bars: bars) }
  let(:output) { capture_output { sut.run } }
  let(:model) { { 'id' => 'claude-opus-4-8' } }

  before do
    stub(bars).read { nil }
    stub(bars).save { nil }
    stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
  end

  describe 'without rate limits' do
    let(:input) do
      { 'context_window' => { 'used_percentage' => 10 }, 'model' => model }
    end

    it('draws the context bar beside the account') do
      expect(output).to match(/🧠.*█.*🎭/)
    end
  end

  describe 'with rate limits' do
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 41 },
        'model' => model,
        'rate_limits' => {
          'five_hour' => { 'used_percentage' => 41, 'resets_at' => reset_hour },
          'seven_day' => { 'used_percentage' => 4, 'resets_at' => reset_week }
        }
      }
    end

    let(:pomo) { Object.new }
    let(:cache_store) { Object.new }
    let(:cache) { Object.new }
    let(:registry) { Object.new }
    let(:current_dude) { Object.new }
    let(:dude_usage) { Object.new }

    let(:reset_hour) { Time.now.to_i + 3600 }
    let(:reset_week) { Time.now.to_i + 86400 * 3 }

    let(:expected) do
      colors = Dude::StatusLine::Format::COLORS
      "#{colors[:yellow]}🧠 ████░░░░░#{colors[:reset]} " \
        "#{colors[:green]}🌞 ████░░░░░#{colors[:reset]} " \
        "#{colors[:green]}🌛 █░░░░░░░░#{colors[:reset]} 🎭\n"
    end

    before do
      stub(pomo).to_s { nil }
      stub(Dude::Pomo::Pomo).new { pomo }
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

    it('renders the bar without a background band') do
      expect(output).to eq(expected)
    end
  end
end
