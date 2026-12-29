require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/update'

module Dude
  module Launch
    describe Update do
      let(:sut) { described_class.new }
      let(:status) { Object.new }
      let(:updated) do
        "Updating installed gems\nUpdating duder\n" \
          "Gems updated: concurrent-ruby cronex duder elint thor tzinfo " \
          "unicode\n"
      end
      let(:nothing) do
        "Updating installed gems\nNothing to update\n" \
          "Gems already up-to-date: duder\n"
      end
      let(:stderr) do
        "ERROR:  While executing gem ... (Gem::RemoteFetcher::FetchError)\n" \
          "    Errno::ECONNREFUSED: Failed to open TCP connection to " \
          "127.0.0.1:9 for \"127.0.0.1\" port 9) " \
          "(https://rubygems.org/specs.4.8.gz) " \
          "(Gem::RemoteFetcher::FetchError)\n" \
          "\t/opt/homebrew/Cellar/ruby/4.0.5/lib/ruby/4.0.0/rubygems/" \
          "remote_fetcher.rb:269:in 'Gem::RemoteFetcher#fetch_path'\n"
      end
      let(:denied) do
        "ERROR:  You don't have write permissions for the " \
          "/Library/Ruby/Gems/2.6.0 directory.\n"
      end
      let(:was) { "duder (0.2.6)\n" }
      let(:list) { "duder (0.2.7)\n" }
      let(:kept) { "duder (0.2.7.56, 0.2.6)\n" }
      let(:installed) { "duder (0.2.7)\n" }

      context 'when gem updates duder' do
        before do
          stub(status).success? { true }
          mock(Shell).capture2(*Update::LIST) { [was, status] }
          mock(Shell).capture3(*Update::UPDATE) { [updated, '', status] }
          mock(Shell).capture2(*Update::LIST) { [list, status] }
          mock(Terminal).puts('0.2.6 → 0.2.7')
        end

        it('prints the old and the new version') { sut.run }
      end

      context 'when gem finds nothing new' do
        before do
          stub(status).success? { true }
          mock(Shell).capture2(*Update::LIST) { [kept, status] }
          mock(Shell).capture3(*Update::UPDATE) { [nothing, '', status] }
          mock(Terminal).puts('0.2.7.56 is the newest')
        end

        it('says that the version is the newest') { sut.run }
      end

      context 'when gem finds nothing new with one installed version' do
        before do
          stub(status).success? { true }
          mock(Shell).capture2(*Update::LIST) { [installed, status] }
          mock(Shell).capture3(*Update::UPDATE) { [nothing, '', status] }
          mock(Terminal).puts('0.2.7 is the newest')
        end

        it('says that the version is the newest') { sut.run }
      end

      context 'when gem fails offline' do
        before do
          stub(status).success? { false }
          stub(Shell).capture2(*Update::LIST) { [was, status] }
          mock(Shell).capture3(*Update::UPDATE) { [nil, stderr, status] }
          mock(Terminal).abort('cannot reach rubygems.org')
        end

        it('refuses that it cannot reach rubygems.org') { sut.run }
      end

      context 'when gem fails with another error' do
        before do
          stub(status).success? { false }
          stub(Shell).capture2(*Update::LIST) { [was, status] }
          mock(Shell).capture3(*Update::UPDATE) { [nil, denied, status] }
          mock(Terminal).abort(
            "You don't have write permissions for the " \
            '/Library/Ruby/Gems/2.6.0 directory.'
          )
        end

        it('refuses with the reason line of gem') { sut.run }
      end

      context 'when gem fails without an error line' do
        before do
          stub(status).success? { false }
          stub(Shell).capture2(*Update::LIST) { [was, status] }
          mock(Shell).capture3(*Update::UPDATE) { [nil, '', status] }
          mock(Terminal).abort('gem did not run')
        end

        it('refuses that gem did not run') { sut.run }
      end

      context 'when there is no gem program' do
        before do
          stub(Shell).capture2(*Update::LIST) { [was, status] }
          mock(Shell).capture3(*Update::UPDATE) { nil }
          mock(Terminal).abort('gem did not run')
        end

        it('refuses that gem did not run') { sut.run }
      end
    end
  end
end
