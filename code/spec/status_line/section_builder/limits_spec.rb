require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/section_builder'

describe Dude::StatusLine::SectionBuilder, 'limits' do
  include RR::DSL

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

  let(:sut) do
    described_class.new(
      session, nil, 0, 0, account: account, sun: sun, week: week, spend: spend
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

  before do
    stub(account).subscription? { true }
    stub(sun).new(session) { band }
    stub(week).new(session) { band }
    stub(band).call { nil }
    stub(band).dude_list_data { nil }
    dont_allow(spend).new(anything)
  end

  it('has a green sun') { expect(usage[0]).to eq("\e[32m🌞 ████░░░░░\e[0m") }
  it('then a green moon') { expect(usage[1]).to eq("\e[32m🌛 █░░░░░░░░\e[0m") }

  context 'when the use runs ahead of the clock' do
    before { [hours, days].each { |use| use['used_percentage'] = 99 } }

    it('has a yellow sun') { expect(usage[0]).to start_with("\e[38;5;226m🌞") }
    it('has a yellow moon') { expect(usage[1]).to start_with("\e[38;5;226m🌛") }
  end

  context 'with only the five hours' do
    before { limits.delete('seven_day') }

    it('has an empty moon') { expect(usage[1]).to include('🌛 ░░░░░░░░░') }
  end

  context 'with only the seven days' do
    before { limits.delete('five_hour') }

    it('has an empty sun first') { expect(usage[0]).to include('🌞 ░░░░░░░░░') }
    it('has the moon after it') { expect(usage[1]).to include('🌛 █░░░░░░░░') }
  end

  context 'before the first API answer' do
    let(:session) { {} }

    before { dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch }

    it('has an empty sun') { expect(usage[0]).to include('🌞 ░░░░░░░░░') }
    it('has an empty moon') { expect(usage[1]).to include('🌛 ░░░░░░░░░') }
  end
end
