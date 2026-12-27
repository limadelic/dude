require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'
require_relative '../examples/fresh_usage_cache'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'made-up home'

  describe 'account type' do
    let(:sut) { described_class.new(input.to_json) }
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 30 },
        'model' => { 'id' => 'claude-opus-4-8' }
      }
    end

    context 'on Max before the first API answer' do
      before do
        write_organization_type('claude_max')
        dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
        dont_allow(Dude::StatusLine::Spend::AnthropicSpendClient).new
        dont_allow(Dude::StatusLine::Spend::EnterpriseSpendProvider).new
      end

      it 'shows empty sun and moon bars' do
        output = strip(capture_output { sut.run })

        expect(output).to include('🌞 ░░░░░░░░░')
        expect(output).to include('🌛 ░░░░░░░░░')
      end
    end

    context 'on Max after the first API answer' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 30 },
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
        write_organization_type('claude_max')
        dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      end

      it 'shows the rate limit bars' do
        output = strip(capture_output { sut.run })

        expect(output).to include('🌞')
        expect(output).to include('🌛')
      end
    end

    context 'on an organization type that is not a subscription' do
      let(:spend) { Object.new }
      let(:provider) { Object.new }

      before do
        write_organization_type('claude_other')
        stub(Dude::StatusLine::Spend::AnthropicToken).fetch { 'test_token' }
        stub(Dude::StatusLine::Spend::EnterpriseSpendProvider).new(anything) { provider }
        stub(provider).get { spend }
        stub(spend).daily_bar { '🌞 enterprise_daily' }
        stub(spend).monthly_bar { '🌛 enterprise_monthly' }
      end

      it 'shows the enterprise spend bars' do
        output = strip(capture_output { sut.run })

        expect(output).to include('🌞 enterprise_daily')
        expect(output).to include('🌛 enterprise_monthly')
      end
    end

    context 'when the claude file is missing' do
      before do
        stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      end

      it 'shows no sun or moon bars' do
        output = strip(capture_output { sut.run })

        expect(output).not_to include('🌞')
        expect(output).not_to include('🌛')
      end
    end

    context 'when the claude file is broken' do
      before do
        write_claude_json('{ "oauthAccount": ')
        stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      end

      it 'shows no sun or moon bars' do
        output = strip(capture_output { sut.run })

        expect(output).not_to include('🌞')
        expect(output).not_to include('🌛')
      end
    end
  end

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

    context 'with rate_limits key (Pro/Max)' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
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

      it 'renders both sun and moon emojis' do
        output = capture_output { sut.run }

        expect(output).to include('🌞')
        expect(output).to include('🌛')
      end
    end

    context 'without rate_limits key (Enterprise)' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
          'model' => { 'id' => 'claude-opus-4-8' }
        }
      end

      before do
        stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      end

      it 'renders neither sun nor moon emojis' do
        output = capture_output { sut.run }

        expect(output).not_to include('🌞')
        expect(output).not_to include('🌛')
      end

      it 'still renders context bar' do
        output = capture_output { sut.run }

        expect(output).to include('█')
        expect(output).to include('🧠')
        expect(output).to include('🎭')
      end
    end

    context 'with only five_hour rate limit' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
          'model' => { 'id' => 'claude-opus-4-8' },
          'rate_limits' => {
            'five_hour' => {
              'used_percentage' => 41,
              'resets_at' => (Time.now.to_i + 3600)
            }
          }
        }
      end

      it 'renders empty moon bar' do
        output = strip(capture_output { sut.run })

        expect(output).to include('🌛 ░░░░░░░░░')
      end
    end

    context 'with only seven_day rate limit' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
          'model' => { 'id' => 'claude-opus-4-8' },
          'rate_limits' => {
            'seven_day' => {
              'used_percentage' => 4,
              'resets_at' => (Time.now.to_i + 86400 * 3)
            }
          }
        }
      end

      it 'renders empty sun bar before moon' do
        output = strip(capture_output { sut.run })

        expect(output.index('🌞 ░░░░░░░░░')).to be < output.index('🌛')
      end
    end
  end

  describe 'band rendering' do
    let(:sut) { described_class.new(input.to_json) }
    let(:cache) { instance_double(Dude::Transcript::Tally::Cache) }
    let(:cache_store) { instance_double(Dude::Transcript::Tally::CacheStore) }
    let(:registry) { instance_double(Dude::Transcript::DudeRegistry) }
    let(:current_dude) { instance_double(Dude::Transcript::CurrentDude) }
    let(:dude_usage) { instance_double(Dude::Transcript::DudeUsage) }
    let(:band) { instance_double(Dude::Transcript::Band) }
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 10 },
        'model' => { 'id' => 'claude-opus-4-8' },
        'rate_limits' => {
          'five_hour' => {
            'used_percentage' => 41,
            'resets_at' => (Time.now.to_i + 3600)
          }
        }
      }
    end

    before do
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      stub(Dude::Transcript::Tally::CacheStore).new { cache_store }
      stub(cache_store).load { cache }
      stub(cache).session_ids { [] }
      stub(Dude::Transcript::DudeRegistry).new { registry }
      stub(registry).load
      stub(registry).roster { {} }
      stub(Dude::Transcript::CurrentDude).new { current_dude }
      stub(Dude::Transcript::DudeUsage).new { dude_usage }
      stub(Dude::Transcript::Band).new { band }
    end

    context 'when cache loads successfully and band is computed' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).ratio { 2.5 }
        stub(dude_usage).active_count { 2 }
        stub(band).color { :yellow }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌞 bar')
        end
      end

      it 'passes band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌞 bar')
      end
    end

    context 'when dude is nil' do
      before do
        stub(current_dude).call { nil }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌞 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌞')
      end
    end

    context 'when cache is empty' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).active_count { 0 }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌞 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌞')
      end
    end

    context 'when active_count is 1 (solo)' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).active_count { 1 }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌞 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌞')
      end
    end

    context 'when band color is nil (green)' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).ratio { 1.5 }
        stub(dude_usage).active_count { 2 }
        stub(band).color { nil }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌞 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌞')
      end
    end

    context 'when input lacks rate_limits' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
          'model' => { 'id' => 'claude-opus-4-8' }
        }
      end

      it 'does not compute band' do
        output = capture_output { sut.run }

        expect(output).not_to include('🌞')
      end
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

  describe 'dude_list rendering' do
    let(:sut) do
      described_class.new(input.to_json)
    end
    let(:registry) { instance_double(Dude::Transcript::DudeRegistry) }
    let(:dude_usage) { instance_double(Dude::Transcript::DudeUsage) }
    let(:dude_list) { instance_double(Dude::StatusLine::DudeList) }
    let(:five_hour_band) { instance_double(Dude::StatusLine::Bands::SunBand) }
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 10 },
        'model' => { 'id' => 'claude-opus-4-8' },
        'rate_limits' => {
          'five_hour' => {
            'used_percentage' => 41,
            'resets_at' => (Time.now.to_i + 3600)
          }
        }
      }
    end

    before do
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      stub(Dude::StatusLine::Bands::SunBand).new { five_hour_band }
      stub(five_hour_band).call { nil }
      stub(five_hour_band).dude_list_data { [dude_usage, registry] }
      stub(Dude::StatusLine::DudeList).new { dude_list }
    end

    context 'when a dude is hot' do
      before do
        stub(dude_list).call { '🧙' }
      end

      it 'shows dude_list after five_hour section' do
        output = capture_output { sut.run }

        expect(output).to match(/🌞.*🧙/)
      end
    end

    context 'when dude_list is empty' do
      before do
        stub(dude_list).call { '' }
      end

      it 'adds no section' do
        output = capture_output { sut.run }

        expect(output).to include('🌞')
        expect(output).not_to include('🧙')
      end
    end

    context 'when five_hour rate_limit is absent' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 10 },
          'model' => { 'id' => 'claude-opus-4-8' },
          'rate_limits' => {
            'seven_day' => {
              'used_percentage' => 4,
              'resets_at' => (Time.now.to_i + 86400 * 3)
            }
          }
        }
      end

      it 'adds no section' do
        output = capture_output { sut.run }

        expect(output).not_to include('🧙')
      end
    end
  end

  describe 'red band rendering' do
    let(:sut) do
      described_class.new(input.to_json)
    end
    let(:band) { instance_double(Dude::Transcript::Band) }
    let(:cache) { instance_double(Dude::Transcript::Tally::Cache) }
    let(:cache_store) { instance_double(Dude::Transcript::Tally::CacheStore) }
    let(:cache_checker) { instance_double(Dude::Transcript::CacheStalenessChecker) }
    let(:registry) { instance_double(Dude::Transcript::DudeRegistry) }
    let(:current_dude) { instance_double(Dude::Transcript::CurrentDude) }
    let(:dude_usage) { instance_double(Dude::Transcript::DudeUsage) }
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 41 },
        'model' => { 'id' => 'claude-opus-4-8' },
        'rate_limits' => {
          'five_hour' => {
            'used_percentage' => 99,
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
      stub(Dude::Transcript::Tally::CacheStore).new { cache_store }
      stub(cache_store).load { cache }
      stub(cache).session_ids { [] }
      stub(Dude::Transcript::DudeRegistry).new { registry }
      stub(registry).load
      stub(registry).roster { {} }
      stub(Dude::Transcript::CurrentDude).new { current_dude }
      stub(Dude::Transcript::DudeUsage).new { dude_usage }
      stub(Dude::Transcript::Band).new { band }
      stub(Dude::Transcript::CacheStalenessChecker).new { cache_checker }
      stub(cache_checker).stale? { false }
      stub(current_dude).call { 'uuid-code' }
      stub(dude_usage).active_count { 2 }
      stub(dude_usage).ratio('uuid-code') { 3.5 }
      stub(band).color { :red }
    end

    it 'renders red background code before sun emoji' do
      output = capture_output { sut.run }

      expect(output).to include("\e[41m🌞")
    end

    it 'renders red background code before moon emoji' do
      output = capture_output { sut.run }

      expect(output).to include("\e[41m🌛")
    end
  end

  describe 'moon band rendering' do
    let(:sut) { described_class.new(input.to_json) }
    let(:cache) { instance_double(Dude::Transcript::Tally::Cache) }
    let(:cache_store) { instance_double(Dude::Transcript::Tally::CacheStore) }
    let(:registry) { instance_double(Dude::Transcript::DudeRegistry) }
    let(:current_dude) { instance_double(Dude::Transcript::CurrentDude) }
    let(:dude_usage) { instance_double(Dude::Transcript::DudeUsage) }
    let(:band) { instance_double(Dude::Transcript::Band) }
    let(:input) do
      {
        'context_window' => { 'used_percentage' => 10 },
        'model' => { 'id' => 'claude-opus-4-8' },
        'rate_limits' => {
          'seven_day' => {
            'used_percentage' => 41,
            'resets_at' => (Time.now.to_i + 86400 * 3)
          }
        }
      }
    end

    before do
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      stub(Dude::Transcript::Tally::CacheStore).new { cache_store }
      stub(cache_store).load { cache }
      stub(cache).session_ids { [] }
      stub(Dude::Transcript::DudeRegistry).new { registry }
      stub(registry).load
      stub(registry).roster { {} }
      stub(Dude::Transcript::CurrentDude).new { current_dude }
      stub(Dude::Transcript::DudeUsage).new { dude_usage }
      stub(Dude::Transcript::Band).new { band }
    end

    context 'when cache loads successfully and band is computed' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).ratio { 2.5 }
        stub(dude_usage).active_count { 2 }
        stub(band).color { :yellow }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌛 bar')
        end
      end

      it 'passes band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌛 bar')
      end
    end

    context 'when dude is nil' do
      before do
        stub(current_dude).call { nil }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌛 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌛')
      end
    end

    context 'when cache is empty' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).active_count { 0 }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌛 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌛')
      end
    end

    context 'when band color is nil (green)' do
      before do
        stub(current_dude).call { 'uuid-code' }
        stub(dude_usage).ratio { 1.5 }
        stub(dude_usage).active_count { 2 }
        stub(band).color { nil }
        stub(Dude::StatusLine::RateLimit).new do
          double(to_s: '🌛 bar')
        end
      end

      it 'passes no band to rate_limit' do
        output = capture_output { sut.run }

        expect(output).to include('🌛')
      end
    end
  end
end
