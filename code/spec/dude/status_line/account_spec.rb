require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/account'

describe Dude::StatusLine::Account do
  include RR::DSL
  include_context 'made-up home'

  let(:sut) { described_class.new(session) }
  let(:session) { {} }
  let(:reader) { Object.new }
  let(:account) { {} }

  def save_account
    write_claude_json(JSON.generate('oauthAccount' => account))
  end

  describe 'email' do
    context 'with an email in claude.json' do
      let(:account) { { 'emailAddress' => 'ham@example.test' } }

      before { save_account }

      it('is the email') { expect(sut.email).to eq('ham@example.test') }
    end

    context 'without an email in claude.json' do
      before { save_account }

      it('is nil') { expect(sut.email).to be_nil }
    end

    context 'without a file' do
      it('is nil') { expect(sut.email).to be_nil }
    end

    context 'with a broken file' do
      before { write_claude_json('{ "oauthAccount": ') }

      it('is nil') { expect(sut.email).to be_nil }
    end
  end

  describe 'subscription?' do
    context 'with rate_limits, which needs no file' do
      let(:session) { { 'rate_limits' => { 'five_hour' => {} } } }
      let(:sut) { described_class.new(session, reader:) }

      before { dont_allow(reader).read_json }

      it('is a subscription') { expect(sut.subscription?).to be true }
    end

    context 'with empty rate_limits in the session' do
      let(:session) { { 'rate_limits' => {} } }

      it('is a subscription') { expect(sut.subscription?).to be true }
    end

    context 'without rate_limits and a Max organization' do
      let(:account) { { 'organizationType' => 'claude_max' } }

      before { save_account }

      it('is a subscription') { expect(sut.subscription?).to be true }
    end

    context 'without rate_limits and a Pro organization' do
      let(:account) { { 'organizationType' => 'claude_pro' } }

      before { save_account }

      it('is a subscription') { expect(sut.subscription?).to be true }
    end

    context 'without rate_limits and an unknown organization' do
      let(:account) { { 'organizationType' => 'claude_other' } }

      before { save_account }

      it('is not a subscription') { expect(sut.subscription?).to be false }
    end

    context 'without rate_limits and no file' do
      it('is not a subscription') { expect(sut.subscription?).to be false }
    end

    context 'without rate_limits and a broken file' do
      before { write_claude_json('{ "oauthAccount": ') }

      it('is not a subscription') { expect(sut.subscription?).to be false }
    end

    context 'without rate_limits and no oauthAccount' do
      before { write_claude_json('{}') }

      it('is not a subscription') { expect(sut.subscription?).to be false }
    end

    context 'without rate_limits and a null oauthAccount' do
      before { write_claude_json('{ "oauthAccount": null }') }

      it('is not a subscription') { expect(sut.subscription?).to be false }
    end
  end

  describe 'one read of the file' do
    let(:sut) { described_class.new(session, reader:) }
    let(:path) { File.expand_path('~/.claude.json') }
    let(:email) { 'ham@example.test' }
    let(:account) do
      { 'emailAddress' => email, 'organizationType' => 'claude_max' }
    end
    let(:answers) { [sut.email, sut.subscription?] }

    before do
      mock(reader).read_json(path) { { 'oauthAccount' => account } }.once
    end

    it('answers both from one read') { expect(answers).to eq([email, true]) }
  end
end
