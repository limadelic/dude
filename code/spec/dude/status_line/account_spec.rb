require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/account'

describe Dude::StatusLine::Account do
  include RR::DSL
  include_context 'made-up home'

  let(:sut) { described_class.new(session) }
  let(:session) { {} }

  describe 'email' do
    context 'with an email in claude.json' do
      before do
        account = { 'emailAddress' => 'ham@example.test' }
        write_claude_json(JSON.generate('oauthAccount' => account))
      end

      it 'is the email' do
        expect(sut.email).to eq('ham@example.test')
      end
    end

    context 'without an email in claude.json' do
      before do
        write_claude_json(JSON.generate('oauthAccount' => {}))
      end

      it 'is nil' do
        expect(sut.email).to be_nil
      end
    end

    context 'without a file' do
      it 'is nil' do
        expect(sut.email).to be_nil
      end
    end

    context 'with a file that is not a hash' do
      before do
        write_claude_json('[]')
      end

      it 'is nil' do
        expect(sut.email).to be_nil
      end
    end
  end

  describe 'subscription?' do
    context 'with rate_limits in the session' do
      let(:session) { { 'rate_limits' => { 'five_hour' => {} } } }

      before do
        dont_allow(JSON).load_file
      end

      it 'is a subscription without reading the file' do
        expect(sut.subscription?).to be true
      end
    end

    context 'with empty rate_limits in the session' do
      let(:session) { { 'rate_limits' => {} } }

      it 'is a subscription' do
        expect(sut.subscription?).to be true
      end
    end

    context 'without rate_limits and a Max organization' do
      before do
        write_organization_type('claude_max')
      end

      it 'is a subscription' do
        expect(sut.subscription?).to be true
      end
    end

    context 'without rate_limits and a Pro organization' do
      before do
        write_organization_type('claude_pro')
      end

      it 'is a subscription' do
        expect(sut.subscription?).to be true
      end
    end

    context 'without rate_limits and an unknown organization' do
      before do
        write_organization_type('claude_other')
      end

      it 'is not a subscription' do
        expect(sut.subscription?).to be false
      end
    end

    context 'without rate_limits and no file' do
      it 'is not a subscription' do
        expect(sut.subscription?).to be false
      end
    end

    context 'without rate_limits and a broken file' do
      before do
        write_claude_json('{ "oauthAccount": ')
      end

      it 'is not a subscription' do
        expect(sut.subscription?).to be false
      end
    end

    context 'without rate_limits and a file that is not a hash' do
      before do
        write_claude_json('[]')
      end

      it 'is not a subscription' do
        expect(sut.subscription?).to be false
      end
    end

    context 'without rate_limits and a null oauthAccount' do
      before do
        write_claude_json('{ "oauthAccount": null }')
      end

      it 'is not a subscription' do
        expect(sut.subscription?).to be false
      end
    end
  end
end
