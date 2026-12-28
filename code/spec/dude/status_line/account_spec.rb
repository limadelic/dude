require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/account'

module Dude
  module StatusLine
    describe Account do
      let(:path) { File.expand_path('~/.claude.json') }
      let(:session) { {} }
      let(:sut) { described_class.new(session) }

      def text_is(text)
        stub(files).text(path, encoding: 'UTF-8') { text }
      end

      def reads(data)
        text_is(data && JSON.generate(data))
      end

      def file_has(account)
        reads('oauthAccount' => account)
      end

      def broken_file = text_is('{ nope')

      describe 'email' do
        let(:email) { sut.email }

        context 'with an email in claude.json' do
          before { file_has('emailAddress' => 'ham@example.test') }

          it('is the email') { expect(email).to eq('ham@example.test') }
        end

        context 'without an email in claude.json' do
          before { file_has({}) }

          it('is nil') { expect(email).to be_nil }
        end

        context 'without a file' do
          before { reads(nil) }

          it('is nil when the file is missing') { expect(email).to be_nil }
        end

        context 'with a broken file' do
          before { broken_file }

          it('is nil when the file is broken') { expect(email).to be_nil }
        end

        context 'with a file that has bad encoding' do
          before do
            stub(files).text(path, encoding: 'UTF-8') { raise EncodingError }
          end

          it('is nil when the encoding is bad') { expect(email).to be_nil }
        end

        context 'with a file that cannot be read' do
          before { text_is(nil) }

          it('is nil when the file cannot be read') { expect(email).to be_nil }
        end

        context 'with no files given' do
          let(:sut) { described_class.new(session) }

          before { reads({}) }

          it('reads the claude.json of the home') { expect(email).to be_nil }
        end
      end

      describe 'subscription?' do
        let(:subscribed) { sut.subscription? }

        context 'with rate_limits in the session' do
          let(:session) { { 'rate_limits' => { 'five_hour' => {} } } }

          it('is a subscription') { expect(subscribed).to be true }
        end

        context 'with rate_limits it does not read the file' do
          let(:session) { { 'rate_limits' => { 'five_hour' => {} } } }

          before { dont_allow(files).new }

          it('is a subscription') { expect(subscribed).to be true }
        end

        context 'with empty rate_limits in the session' do
          let(:session) { { 'rate_limits' => {} } }

          it('is a subscription') { expect(subscribed).to be true }
        end

        context 'without rate_limits and a Max organization' do
          before { file_has('organizationType' => 'claude_max') }

          it('is a Max subscription') { expect(subscribed).to be true }
        end

        context 'without rate_limits and a Pro organization' do
          before { file_has('organizationType' => 'claude_pro') }

          it('is a Pro subscription') { expect(subscribed).to be true }
        end

        context 'without rate_limits and an unknown organization' do
          before { file_has('organizationType' => 'claude_other') }

          it('is not a subscription') { expect(subscribed).to be false }
        end

        context 'without rate_limits and no file' do
          before { reads(nil) }

          it('is no subscription without a file') do
            expect(subscribed).to be false
          end
        end

        context 'without rate_limits and a broken file' do
          before { broken_file }

          it('is not a subscription when broken') do
            expect(subscribed).to be false
          end
        end

        context 'without rate_limits and no oauthAccount' do
          before { reads({}) }

          it('no subscription, no account') { expect(subscribed).to be false }
        end

        context 'without rate_limits and a null oauthAccount' do
          before { reads('oauthAccount' => nil) }

          it('is not a subscription when null') do
            expect(subscribed).to be false
          end
        end
      end

      describe 'enterprise?' do
        let(:enterprise) { sut.enterprise? }

        context 'without rate_limits and an enterprise organization' do
          before { file_has('organizationType' => 'claude_enterprise') }

          it('is enterprise') { expect(enterprise).to be true }
        end

        context 'without rate_limits and a Max organization' do
          before { file_has('organizationType' => 'claude_max') }

          it('is not enterprise for Max') { expect(enterprise).to be false }
        end
      end
    end
  end
end
