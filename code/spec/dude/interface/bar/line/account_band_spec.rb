require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/bar/line/account_band'

module Dude
  module Interface
    describe Bar::Line::AccountBand do
      let(:account) { Object.new }
      let(:sut) { described_class.new(account) }
      let(:email) { 'ham@example.test' }
      let(:map) { { 'ham@' => '🐹', 'mus@' => '🐭' } }
      let(:map_json) { File.expand_path('~/.claude/dude/accounts.json') }
      let(:text) { JSON.generate(map) }

      before do
        stub(account).email { email }
        stub(Files).read(map_json, encoding: 'UTF-8') { text }
      end

      it('returns the emoji of the key') { expect(sut.call).to eq('🐹') }

      context 'with another key' do
        let(:email) { 'mus@example.test' }

        it('returns its emoji') { expect(sut.call).to eq('🐭') }
      end

      context 'with two keys that match' do
        let(:map) { { 'ham' => '🐹', 'ham@' => '🐭' } }

        it('returns the first key emoji') { expect(sut.call).to eq('🐹') }
      end

      context 'with no key that matches' do
        let(:email) { 'zed@example.test' }

        it('returns the name before the at') { expect(sut.call).to eq('zed') }
      end

      context 'with a key inside the email' do
        let(:email) { 'xham@example.test' }

        it('skips a key inside the email') { expect(sut.call).to eq('xham') }
      end

      context 'without a map file' do
        let(:text) { raise Files::Gone, map_json }

        it('returns the name before the at') { expect(sut.call).to eq('ham') }
      end

      context 'without a readable map file' do
        let(:text) { raise Files::Refused, map_json }

        it('returns the name before the at') { expect(sut.call).to eq('ham') }
      end

      context 'with a map file that is not JSON' do
        let(:text) { '{"ham":' }

        it('returns the name before the at') { expect(sut.call).to eq('ham') }
      end

      context 'without an email' do
        let(:email) { nil }

        it('returns nil') { expect(sut.call).to be_nil }
      end

      context 'with an email with no at' do
        let(:email) { 'example' }

        it('returns the whole email') { expect(sut.call).to eq('example') }
      end

      context 'with an email that starts with at' do
        let(:email) { '@example.test' }

        it('returns nil') { expect(sut.call).to be_nil }
      end
    end
  end
end
