require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/section_builder'

describe Dude::StatusLine::SectionBuilder, 'bands' do
  include RR::DSL

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

  let(:sut) do
    described_class.new(
      session, nil, 0, 0, account: account, sun: sun, week: week
    )
  end
  let(:usage) { sut.build(%w[usage]).compact }
  let(:session) { { 'rate_limits' => limits } }
  let(:limits) { { 'five_hour' => use, 'seven_day' => use } }
  let(:use) { { 'used_percentage' => 41 } }
  let(:account) { Object.new }
  let(:sun) { Object.new }
  let(:week) { Object.new }
  let(:hours) { Object.new }
  let(:days) { Object.new }
  let(:colors) { [nil, nil] }

  before do
    stub(account).subscription? { true }
    stub(sun).new(session) { hours }
    stub(week).new(session) { days }
    stub(hours).call { colors[0] }
    stub(days).call { colors[1] }
    stub(hours).dude_list_data { nil }
  end

  it('has a plain sun') { expect(usage[0]).to eq("\e[32m🌞 ████░░░░░\e[0m") }
  it('has a plain moon') { expect(usage[1]).to eq("\e[32m🌛 ████░░░░░\e[0m") }

  context 'when the hours are yellow' do
    let(:colors) { [:yellow, nil] }

    it('paints the sun') { expect(usage[0]).to include("\e[48;5;226m🌞") }
    it('leaves the moon') { expect(usage[1]).to start_with("\e[32m🌛") }
  end

  context 'when the days are yellow' do
    let(:colors) { [nil, :yellow] }

    it('leaves the sun') { expect(usage[0]).to start_with("\e[32m🌞") }
    it('paints the moon') { expect(usage[1]).to include("\e[48;5;226m🌛") }
  end

  context 'when both are red' do
    let(:colors) { %i[red red] }

    it('paints the sun') { expect(usage[0]).to include("\e[41m🌞") }
    it('paints the moon') { expect(usage[1]).to include("\e[41m🌛") }
  end

  context 'without a five hour window' do
    let(:limits) { { 'seven_day' => use } }

    before { dont_allow(sun).new(session) }

    it('makes no sun band') { expect(usage[0]).to start_with("\e[32m🌞") }
  end

  context 'without parts' do
    let(:sut) { described_class.new(session, nil, 0, 0) }
    let(:colors) { %i[red yellow] }

    before do
      mock(Dude::StatusLine::Account).new(session) { account }
      mock(Dude::StatusLine::Bands::SunBand).new(session) { hours }
      mock(Dude::StatusLine::Bands::WeekBand).new(session) { days }
    end

    it('asks the real bands') { expect(usage.join).to match(/\[41m🌞.*226m🌛/) }
  end
end
