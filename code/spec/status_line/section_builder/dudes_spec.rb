require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/section_builder'

describe Dude::StatusLine::SectionBuilder, 'dudes' do
  include RR::DSL

  let(:sut) do
    described_class.new(
      session, nil, 0, 0, account: account, sun: sun, week: week, list: list
    )
  end
  let(:usage) { sut.build(%w[usage]).compact }
  let(:session) { { 'rate_limits' => { 'five_hour' => {} } } }
  let(:account) { Object.new }
  let(:sun) { Object.new }
  let(:week) { Object.new }
  let(:list) { Object.new }
  let(:band) { Object.new }
  let(:dudes) { Object.new }
  let(:data) { %w[usage registry] }

  before do
    stub(account).subscription? { true }
    mock(band).call { nil }
  end

  context 'with the five hours' do
    before do
      dont_allow(week).new(session)
      mock(sun).new(session) { band }
      mock(band).list_data { data }
    end

    context 'when a dude is hot' do
      before do
        mock(list).new('usage', 'registry') { dudes }
        mock(dudes).call { '🧙' }
      end

      it('is after the sun') { expect(usage).to match([/🌞/, '🧙', /🌛/]) }
    end

    context 'when no dude is hot' do
      before do
        mock(list).new('usage', 'registry') { dudes }
        mock(dudes).call { '' }
      end

      it('is not there') { expect(usage).to match([/🌞/, /🌛/]) }
    end

    context 'when the list fails' do
      let(:failure) { TypeError.new("String can't be coerced into Integer") }

      before do
        mock(list).new('usage', 'registry') { dudes }
        mock(dudes).call { raise failure }
      end

      it('is not there') { expect(usage).to match([/🌞/, /🌛/]) }
    end

    context 'when the cache is stale' do
      let(:data) { nil }

      before do
        stub(list).new { dudes }
        stub(dudes).call { '🧙' }
      end

      it('is not there') { expect(usage).to match([/🌞/, /🌛/]) }
    end
  end

  context 'with only the seven days' do
    let(:session) { { 'rate_limits' => { 'seven_day' => {} } } }

    before do
      stub(sun).new(session) { band }
      stub(band).list_data { data }
      stub(list).new('usage', 'registry') { dudes }
      stub(dudes).call { '🧙' }
      mock(week).new(session) { band }
    end

    it('is not there') { expect(usage).to match([/🌞/, /🌛/]) }
  end
end
