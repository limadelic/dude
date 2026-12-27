require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'
require_relative '../examples/fresh_usage_cache'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'made-up home'

  let(:sut) { described_class.new(input.to_json) }
  let(:colors) { Dude::StatusLine::Format::COLORS }
  let(:model) { { 'id' => 'claude-opus-4-8' } }
  let(:reset_hour) { Time.now.to_i + 3600 }
  let(:reset_week) { Time.now.to_i + 86400 * 3 }
  let(:five_hour) { { 'used_percentage' => 41, 'resets_at' => reset_hour } }
  let(:seven_day) { { 'used_percentage' => 4, 'resets_at' => reset_week } }
  let(:limits) { { 'five_hour' => five_hour, 'seven_day' => seven_day } }
  let(:sun_value) { nil }
  let(:week_value) { nil }
  let(:dude_usage) { Object.new }
  let(:registry) { Object.new }
  let(:dude_list) { Object.new.tap { |list| stub(list).call { '🧙' } } }
  let(:sun_band) do
    Object.new.tap do |band|
      stub(band).call { sun_value }
      stub(band).dude_list_data { [dude_usage, registry] }
    end
  end
  let(:week_band) do
    Object.new.tap { |band| stub(band).call { week_value } }
  end
  let(:spend) do
    Object.new.tap do |bar|
      stub(bar).daily_bar { '🌞 ██░░░░░░░' }
      stub(bar).monthly_bar { '🌛 ███░░░░░░' }
    end
  end
  let(:provider) { Object.new.tap { |p| stub(p).get { spend } } }
  let(:pomo) { Object.new.tap { |p| stub(p).to_s } }

  def set_account(type, email)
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
        'rate_limits' => { 'five_hour' => five_hour }
      }
    end
    let(:builder) { Dude::StatusLine::SectionBuilder.new(session, {}, 41, 10) }
    let(:piece) { builder.build(['context']) }

    def models(activity)
      Dude::StatusLine::SectionBuilder.new(session, activity, 41, 10)
        .build(['models'])
    end

    before do
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      dont_allow(Dude::StatusLine::Bands::SunBand).new
      dont_allow(Dude::StatusLine::Spend::EnterpriseSpendProvider).new
    end

    it('computes only the asked piece') { expect(piece.size).to eq(1) }

    it('reads no activity as none') { expect(models(nil)).to eq(models({})) }
  end

  describe 'the whole bar' do
    let(:shown) { capture_output { sut.run } }

    before do
      bar = File.join(ENV.fetch('HOME'), '.claude', 'dude', 'bar.json')
      FileUtils.mkdir_p(File.dirname(bar))
      pieces = { 'pomo' => true, 'account' => true }
      File.write(bar, JSON.generate('pieces' => pieces))
      stub(Dude::Pomo::Pomo).new { pomo }
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { 'test_token' }
      stub(Dude::StatusLine::Bands::SunBand).new { sun_band }
      stub(Dude::StatusLine::Bands::WeekBand).new { week_band }
      stub(Dude::StatusLine::DudeList).new { dude_list }
      stub(Dude::StatusLine::Spend::EnterpriseSpendProvider)
        .new(anything) { provider }
    end

    context 'on a subscription' do
      let(:input) do
        {
          'context_window' => { 'used_percentage' => 41 },
          'model' => model,
          'rate_limits' => limits
        }
      end
      let(:pinned) do
        "\e[38;5;226m🧠 ████░░░░░\e[0m " \
          "\e[32m🌞 ████░░░░░\e[0m 🧙 \e[32m🌛 █░░░░░░░░\e[0m 🎭 🐹\n"
      end
      let(:sun_bar) { "#{colors[:green]}🌞 ████░░░░░" }
      let(:sun_green) { "#{colors[:green]}🌞" }
      let(:week_green) { "#{colors[:green]}🌛" }
      let(:yellow) { colors[:bg_yellow] }
      let(:red) { colors[:bg_red] }
      let(:sun_five) { { 'used_percentage' => 78, 'resets_at' => reset_hour } }
      let(:week_56) { { 'used_percentage' => 56, 'resets_at' => reset_week } }

      before { set_account('claude_max', 'ham@example.test') }

      it('pins the line') { expect(shown).to eq(pinned) }

      it('hides an absent band') { expect(shown).not_to include(yellow) }

      context 'with an email that matches no key' do
        before { set_account('claude_max', 'zed@example.test') }

        it('ends the line with no mark') { expect(shown).to end_with("🎭\n") }
      end

      context 'with no five-hour window' do
        let(:limits) { { 'seven_day' => seven_day } }
        let(:sun_value) { :yellow }

        it('shows no dude list') { expect(shown).not_to include('🧙') }

        it('hides a band with no window') { expect(shown).not_to include(yellow) }
      end

      context 'with no resets_at on the five-hour window' do
        let(:five_hour) { { 'used_percentage' => 41 } }

        it('counts a missing reset full') { expect(shown).to include(sun_bar) }
      end

      context 'with a five-hour band value' do
        let(:sun_value) { :yellow }

        it('shows the five-hour band') { expect(shown).to include(yellow) }
      end

      context 'with a five-hour window at 78 percent' do
        let(:five_hour) { sun_five }

        it('colors by five-hour') { expect(shown).to include(sun_green) }
      end

      context 'with a seven-day window at 56 percent' do
        let(:seven_day) { week_56 }

        it('colors by seven-day') { expect(shown).to include(week_green) }
      end

      context 'with a seven-day band value' do
        let(:week_value) { :red }

        it('shows the seven-day band') { expect(shown).to include(red) }
      end
    end

    context 'on enterprise' do
      let(:input) do
        { 'context_window' => { 'used_percentage' => 41 }, 'model' => model }
      end
      let(:pinned) do
        "\e[38;5;226m🧠 ████░░░░░\e[0m 🌞 ██░░░░░░░ 🌛 ███░░░░░░ 🎭 🐰\n"
      end

      before { set_account('claude_enterprise', 'bear@example.test') }

      it('pins the line') { expect(shown).to eq(pinned) }
    end
  end
end
