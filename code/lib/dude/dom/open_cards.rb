require 'json'
require 'open3'
require_relative '../homes'

module Dude
  module Dom
    class OpenCards
      COMMAND = %w[
        gh issue list --state open --limit 1000 --json number,title,body
      ].freeze
      OWNER = /^(?:\*\*)?Owner:(?:\*\*)? `@?([^`]+)`/

      def initialize(folder)
        @folder = folder
      end

      def call
        abort "failed: no folder at #{Homes.tilde(@folder)}" unless folder?

        cards = read
        return 'no cards' if cards.empty?

        cards.map { |card| line(card) }.join("\n")
      end

      private

      def read
        out, err, status = Open3.capture3(*COMMAND, chdir: @folder)
        abort "failed: #{err.lines.first.to_s.strip}" unless status.success?

        JSON.parse(out)
      rescue Errno::ENOENT
        abort 'failed: cannot run gh'
      end

      def folder? = File.directory?(@folder)

      def line(card)
        head = "- ##{card['number']}: #{card['title']}"
        owner = card['body'].to_s[OWNER, 1]
        owner ? "#{head}, #{owner}" : head
      end
    end
  end
end
