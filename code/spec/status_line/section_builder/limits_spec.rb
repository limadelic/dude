require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/section_builder'

describe Dude::StatusLine::SectionBuilder, 'limits' do
  include RR::DSL

  before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

  let(:sut) do
    described_class.new(
      session, nil, 0, {}, account: account, sun: sun, week: week, spend: spend
    )
  end
  let(:usage) { sut.build(%w[usage]).compact }
  let(:session) { { 'rate_limits' => limits } }
  let(:limits) { { 'five_hour' => hours, 'seven_day' => days } }
  let(:hours) { { 'used_percentage' => 41, 'resets_at' => now + 3600 } }
  let(:days) { { 'used_percentage' => 4, 'resets_at' => now + 86400 * 3 } }
  let(:now) { Time.now.to_i }
  let(:account) { Object.new }
  let(:sun) { Object.new }
  let(:week) { Object.new }
  let(:spend) { Object.new }
  let(:band) { Object.new }
  let(:enterprise) { false }
  let(:office) { described_class::ENTERPRISE_MARK }
  let(:paint) { Dude::StatusLine::Format::COLORS }

  def bar(color, emoji, filled)
    "#{paint[color]}#{emoji} #{'█' * filled}#{'░' * (9 - filled)}" \
    "#{paint[:reset]}"
  end

  before do
    stub(account).subscription? { true }
    stub(account).enterprise? { enterprise }
    stub(sun).new(session) { band }
    stub(week).new(session) { band }
    stub(band).call { nil }
    stub(band).list_data { nil }
    dont_allow(spend).new
  end

  it('has a green sun') { expect(usage[0]).to eq(bar(:green, '🌞', 4)) }
  it('then a green moon') { expect(usage[1]).to eq(bar(:green, '🌛', 1)) }

  context 'on enterprise with a window' do
    let(:enterprise) { true }

    it('has the mark before the bars') { expect(usage[0]).to eq(office) }
  end

  context 'when the use runs ahead of the clock' do
    before { [hours, days].each { |use| use['used_percentage'] = 99 } }

    it('has a yellow sun') { expect(usage[0]).to eq(bar(:yellow, '🌞', 9)) }
    it('has a yellow moon') { expect(usage[1]).to eq(bar(:yellow, '🌛', 9)) }
  end

  context 'when the use is level with the clock' do
    let(:hours) { { 'used_percentage' => 80, 'resets_at' => now + 3510 } }

    it('is green at the edge') { expect(usage[0]).to eq(bar(:green, '🌞', 7)) }
  end

  context 'when the use is just past the clock' do
    let(:hours) { { 'used_percentage' => 81, 'resets_at' => now + 3510 } }

    it('is yellow past it') { expect(usage[0]).to eq(bar(:yellow, '🌞', 7)) }
  end

  context 'with only the five hours' do
    before { limits.delete('seven_day') }

    it('has an empty moon') { expect(usage[1]).to eq(bar(:green, '🌛', 0)) }
  end

  context 'with only the seven days' do
    before { limits.delete('five_hour') }

    it('has an empty sun first') { expect(usage[0]).to eq(bar(:green, '🌞', 0)) }
    it('has the moon after it') { expect(usage[1]).to eq(bar(:green, '🌛', 1)) }
  end

  context 'when the week is young and the moon is used' do
    let(:days) { { 'used_percentage' => 55, 'resets_at' => now + 259_200 } }

    it('is green on the moon') { expect(usage[1]).to eq(bar(:green, '🌛', 5)) }
  end

  context 'before the first API answer' do
    let(:session) { {} }

    before { dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch }

    it('has an empty sun') { expect(usage[0]).to eq(bar(:green, '🌞', 0)) }
    it('has an empty moon') { expect(usage[1]).to eq(bar(:green, '🌛', 0)) }
  end
end
