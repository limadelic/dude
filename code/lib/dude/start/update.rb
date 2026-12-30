require_relative '../shell'
require_relative '../terminal'
require_relative 'gems'

module Dude
  module Start
    class Update
      GEM = [Gems.ruby, '-S', 'gem'].freeze
      UPDATE = [*GEM, 'update', 'duder', '--no-document'].freeze
      LIST = [*GEM, 'list', 'duder', '--local', '--exact'].freeze
      NO_RUN = 'gem did not run'.freeze
      UPDATED = 'Gems updated:'.freeze
      VERSION = /\d+(?:\.\d+)+/
      NOISE = /\A[\w:]+:\s+/
      FETCH = 'While executing gem'.freeze
      FETCHER = 'Gem::RemoteFetcher::FetchError'.freeze
      OFFLINE = 'cannot reach rubygems.org'.freeze

      def run
        old, = versions
        out, err, status = Shell.capture3(*UPDATE)
        return Terminal.abort(failure(err)) if failed?(err, status)

        show(old, out.to_s.include?(UPDATED))
      end

      private

      def failed?(err, status)
        !status&.success? || err.to_s.include?('ERROR:')
      end

      def failure(err)
        return OFFLINE if err.to_s.include?(FETCHER)

        lines = err.to_s.lines.map { |line| line.strip.sub(NOISE, '') }
        line = lines.find { |text| !text.start_with?(FETCH) }
        line.to_s.empty? ? NO_RUN : line
      end

      def show(old, updated)
        return Terminal.puts("#{old} is the newest") unless updated

        Terminal.puts("#{old} → #{versions.first}")
      end

      def versions
        out, = Shell.capture2(*LIST)
        out.to_s.scan(VERSION)
      end
    end
  end
end
