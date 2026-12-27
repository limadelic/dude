require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/section_builder'
require_relative '../../lib/dude/status_line/spend/anthropic_token'

describe Dude::StatusLine::SectionBuilder do
  include RR::DSL

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

  let(:colors) { Dude::StatusLine::Format::COLORS }
  let(:model) { { 'id' => 'claude-opus-4-8' } }
  let(:reset_hour) { Time.now.to_i + 3600 }
  let(:reset_week) { Time.now.to_i + 86400 * 3 }
  let(:five_hour) { { 'used_percentage' => 41, 'resets_at' => reset_hour } }
  let(:seven_day) { { 'used_percentage' => 4, 'resets_at' => reset_week } }
  let(:limits) { { 'five_hour' => five_hour, 'seven_day' => seven_day } }
  let(:session) do
    {
      'context_window' => { 'used_percentage' => 41 },
      'model' => model,
      'rate_limits' => limits
    }
  end
  let(:activity) { {} }
  let(:subscribed) { true }
  let(:mark) { '🐹' }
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
  let(:bars) do
    Object.new.tap do |bar|
      stub(bar).daily_bar { '🌞 ██░░░░░░░' }
      stub(bar).monthly_bar { '🌛 ███░░░░░░' }
    end
  end
  let(:provider) { Object.new.tap { |p| stub(p).get { bars } } }
  let(:pomo) { Object.new.tap { |p| stub(p).to_s } }
  let(:models_piece) { Object.new.tap { |m| stub(m).to_s { '🎭' } } }
  let(:band) { Object.new.tap { |b| stub(b).call { mark } } }
  let(:account) do
    Object.new.tap { |a| stub(a).subscription? { subscribed } }
  end
  let(:sun) { Object.new }
  let(:week) { Object.new }
  let(:list) { Object.new }
  let(:spend) { Object.new }
  let(:deps) do
    { account: account, sun: sun, week: week, list: list, spend: spend }
  end
  let(:builder) do
    described_class.new(session, activity, 41, 41, **deps)
  end

  describe 'named pieces' do
    let(:piece) { builder.build(['context']) }

    def models(given)
      described_class.new(session, given, 41, 41, **deps).build(['models'])
    end

    before do
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      dont_allow(sun).new
      dont_allow(spend).new
      dont_allow(Dude::StatusLine::Models).new(session, nil, {})
      stub(Dude::StatusLine::Models).new(session, {}, {}) { models_piece }
    end

    it('computes only the asked piece') { expect(piece.size).to eq(1) }

    it('reads no activity as none') { expect(models(nil)).to eq(['🎭']) }
  end

  describe 'the whole bar' do
    let(:shown) { builder.build }
    let(:usage) { builder.build(['usage']).join(' ') }
    let(:yellow) { colors[:bg_yellow] }
    let(:red) { colors[:bg_red] }
    let(:sun_green) { "#{colors[:green]}🌞" }
    let(:week_green) { "#{colors[:green]}🌛" }
    let(:sun_bar) { "#{colors[:green]}🌞 ████░░░░░" }
    let(:empty_sun) { "#{colors[:green]}🌞 ░░░░░░░░░" }

    before do
      stub(Dude::Pomo::Pomo).new { pomo }
      stub(Dude::StatusLine::Models).new { models_piece }
      stub(Dude::StatusLine::AccountBand).new(account) { band }
      stub(sun).new(session) { sun_band }
      stub(week).new(session) { week_band }
      stub(list).new(dude_usage, registry) { dude_list }
      stub(spend).new(session) { provider }
    end

    context 'on a subscription' do
      let(:pinned) do
        [
          "\e[38;5;226m🧠 ████░░░░░\e[0m",
          "\e[32m🌞 ████░░░░░\e[0m",
          '🧙',
          "\e[32m🌛 █░░░░░░░░\e[0m",
          '🎭',
          '🐹'
        ]
      end
      let(:sun_five) { { 'used_percentage' => 78, 'resets_at' => reset_hour } }
      let(:week_56) { { 'used_percentage' => 56, 'resets_at' => reset_week } }

      it('builds the pieces in line order') { expect(shown).to eq(pinned) }

      it('hides an absent band') { expect(usage).not_to include(yellow) }

      context 'with no account mark' do
        let(:mark) { nil }

        it('drops the account piece') do
          expect(builder.build(['account'])).to eq([])
        end
      end

      context 'with no five-hour window' do
        let(:limits) { { 'seven_day' => seven_day } }
        let(:sun_value) { :yellow }

        it('shows no dude list') { expect(usage).not_to include('🧙') }

        it('empties the five-hour bar') { expect(usage).to include(empty_sun) }

        it('hides a windowless band') { expect(usage).not_to include(yellow) }
      end

      context 'with no resets_at on the five-hour window' do
        let(:five_hour) { { 'used_percentage' => 41 } }

        it('counts a missing reset full') { expect(usage).to include(sun_bar) }
      end

      context 'with a five-hour band value' do
        let(:sun_value) { :yellow }

        it('shows the five-hour band') { expect(usage).to include(yellow) }
      end

      context 'with a five-hour window at 78 percent' do
        let(:five_hour) { sun_five }

        it('colors by five-hour') { expect(usage).to include(sun_green) }
      end

      context 'with a seven-day window at 56 percent' do
        let(:seven_day) { week_56 }

        it('colors by seven-day') { expect(usage).to include(week_green) }
      end

      context 'with a seven-day band value' do
        let(:week_value) { :red }

        it('shows the seven-day band') { expect(usage).to include(red) }
      end

      context 'with a list that raises' do
        let(:pieces) { builder.build(['usage']) }

        before { stub(list).new(dude_usage, registry) { raise 'list is down' } }

        let(:without_list) { [pinned[1], nil, pinned[3]] }

        it('gives no list piece') { expect(pieces).to eq(without_list) }
      end
    end

    context 'on enterprise' do
      let(:subscribed) { false }
      let(:mark) { '🐰' }
      let(:session) do
        { 'context_window' => { 'used_percentage' => 41 }, 'model' => model }
      end
      let(:pinned) do
        [
          "\e[38;5;226m🧠 ████░░░░░\e[0m",
          '🌞 ██░░░░░░░',
          '🌛 ███░░░░░░',
          '🎭',
          '🐰'
        ]
      end

      it('builds the pieces in line order') { expect(shown).to eq(pinned) }
    end
  end

  describe 'with no roles given' do
    let(:five_bar) { "\e[32m🌞 ████░░░░░\e[0m" }
    let(:seven_bar) { "\e[32m🌛 █░░░░░░░░\e[0m" }
    let(:usage_pieces) { [five_bar, '🧙', seven_bar] }
    let(:without) { deps }
    let(:built) { described_class.new(session, activity, 41, 41, **without) }
    let(:usage) { built.build(['usage']) }
    let(:sun_class) { Dude::StatusLine::Bands::SunBand }
    let(:week_class) { Dude::StatusLine::Bands::WeekBand }
    let(:list_class) { Dude::StatusLine::DudeList }
    let(:spend_class) { Dude::StatusLine::Spend::EnterpriseSpendProvider }
    let(:models_class) { Dude::StatusLine::Models }

    before do
      stub(sun).new(session) { sun_band }
      stub(week).new(session) { week_band }
      stub(list).new(dude_usage, registry) { dude_list }
      stub(spend).new(session) { provider }
    end

    context 'with no account' do
      let(:without) { deps.except(:account) }

      before { mock(Dude::StatusLine::Account).new(session) { account } }

      it('takes the account') { expect(usage).to eq(usage_pieces) }
    end

    context 'with no sun band' do
      let(:without) { deps.except(:sun) }

      before { mock(sun_class).new(session) { sun_band } }

      it('takes the sun band') { expect(usage).to eq(usage_pieces) }
    end

    context 'with no week band' do
      let(:without) { deps.except(:week) }

      before { mock(week_class).new(session) { week_band } }

      it('takes the week band') { expect(usage).to eq(usage_pieces) }
    end

    context 'with no dude list' do
      let(:without) { deps.except(:list) }

      before { mock(list_class).new(dude_usage, registry) { dude_list } }

      it('takes the dude list') { expect(usage).to eq(usage_pieces) }
    end

    context 'with no spend provider on enterprise' do
      let(:subscribed) { false }
      let(:without) { deps.except(:spend) }
      let(:bars_pieces) { ['🌞 ██░░░░░░░', '🌛 ███░░░░░░'] }

      before { mock(spend_class).new(session) { provider } }

      it('takes the spend provider') { expect(usage).to eq(bars_pieces) }
    end

    context 'with no counts' do
      let(:models_out) { builder.build(['models']) }

      before { mock(models_class).new(session, activity, {}) { models_piece } }

      it('gives no counts') { expect(models_out).to eq(['🎭']) }
    end
  end
end
