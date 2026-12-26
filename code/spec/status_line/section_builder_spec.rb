require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'
require_relative '../examples/fresh_usage_cache'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'made-up home'

  let(:sut) { described_class.new(input.to_json) }
  let(:model) { { 'id' => 'claude-opus-4-8' } }
  let(:reset_hour) { Time.now.to_i + 3600 }
  let(:reset_week) { Time.now.to_i + 86400 * 3 }
  let(:dude_usage) { instance_double(Dude::Transcript::DudeUsage) }
  let(:registry) { instance_double(Dude::Transcript::DudeRegistry) }
  let(:dude_list) { instance_double(Dude::StatusLine::DudeList, call: '🧙') }
  let(:five_hour_band) do
    instance_double(
      Dude::StatusLine::Bands::SunBand,
      call: nil, dude_list_data: [dude_usage, registry]
    )
  end
  let(:spend) do
    instance_double(
      Dude::StatusLine::Spend::EnterpriseSpend,
      daily_bar: '🌞 ██░░░░░░░', monthly_bar: '🌛 ███░░░░░░'
    )
  end
  let(:provider) { instance_double(Dude::StatusLine::Spend::EnterpriseSpendProvider, get: spend) }

  def write_account(type, email)
    account = { 'organizationType' => type, 'emailAddress' => email }
    write_claude_json(JSON.generate('oauthAccount' => account))
    marks = File.join(ENV.fetch('HOME'), '.claude', 'dude')
    FileUtils.mkdir_p(marks)
    File.write(
      File.join(marks, 'accounts.json'),
      JSON.generate('ham@' => '🐹', 'bear@' => '🐰')
    )
  end

  describe 'named pieces' do
    let(:session) do
      {
        'context_window' => { 'used_percentage' => 41 },
        'rate_limits' => {
          'five_hour' => { 'used_percentage' => 41, 'resets_at' => reset_hour }
        }
      }
    end

    it 'computes only the asked piece' do
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      dont_allow(Dude::StatusLine::Bands::SunBand).new
      dont_allow(Dude::StatusLine::Spend::EnterpriseSpendProvider).new

      builder = Dude::StatusLine::SectionBuilder.new(session, {}, 41, 10)

      expect(builder.build(['context']).size).to eq(1)
    end
  end

  describe 'the whole bar' do
    before do
      bar = File.join(ENV.fetch('HOME'), '.claude', 'dude', 'bar.json')
      FileUtils.mkdir_p(File.dirname(bar))
      pieces = { 'pomo' => true, 'account' => true }
      File.write(bar, JSON.generate('pieces' => pieces))
      stub(Dude::Pomo::Pomo).new { instance_double(Dude::Pomo::Pomo, to_s: nil) }
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { 'test_token' }
      stub(Dude::StatusLine::Bands::SunBand).new { five_hour_band }
      stub(Dude::StatusLine::DudeList).new { dude_list }
      stub(Dude::StatusLine::Spend::EnterpriseSpendProvider).new(anything) { provider }
    end

    context 'on a subscription' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 41 },
          'model' => model,
          'rate_limits' => {
            'five_hour' => {
              'used_percentage' => 41, 'resets_at' => reset_hour
            },
            'seven_day' => { 'used_percentage' => 4, 'resets_at' => reset_week }
          }
        }
      end

      before { write_account('claude_max', 'ham@example.test') }

      it 'pins the line' do
        expect(capture_output { sut.run })
          .to eq(
            "\e[38;5;226m🧠 ████░░░░░\e[0m " \
            "\e[32m🌞 ████░░░░░\e[0m 🧙 \e[32m🌛 █░░░░░░░░\e[0m 🎭 🐹\n"
          )
      end

      context 'with an email that matches no key' do
        before { write_account('claude_max', 'zed@example.test') }

        it 'ends the line with no mark and no stray space' do
          expect(capture_output { sut.run }).to end_with("🎭\n")
        end
      end
    end

    context 'on enterprise' do
      let(:input) do
        { 'context_window' => { 'used_percentage' => 41 }, 'model' => model }
      end

      before { write_account('claude_enterprise', 'bear@example.test') }

      it 'pins the line' do
        expect(capture_output { sut.run })
          .to eq(
            "\e[38;5;226m🧠 ████░░░░░\e[0m 🌞 ██░░░░░░░ 🌛 ███░░░░░░ 🎭 🐰\n"
          )
      end
    end
  end
end
