require 'json'
require_relative '../../files'
require_relative '../../homes'
require_relative '../../shell'
require_relative '../../terminal'

module Dude
  module Dudes
    module Dom
      class OpenCards
        COMMAND = %w[
          gh issue list --state open --limit 1000 --json number,title,body
        ]
        OWNER = /^(?:\*\*)?Owner:(?:\*\*)? `@?([^`]+)`/

        def initialize(folder, dom)
          @folder = folder
          @dom = dom
        end

        def call
          Terminal.abort "no folder at #{Homes.tilde(@folder)}" unless folder?

          cards = read
          return 'no cards' if cards.empty?

          cards.map { |card| line(card) }.join("\n")
        end

        private

        def read
          out, err, status = Shell.capture3(*COMMAND, chdir: @folder)
          Terminal.abort 'cannot run gh' unless status
          return JSON.parse(out) if status.success?

          Terminal.abort(
            "cannot read the cards of #{@dom}: #{err.lines.first.to_s.strip}"
          )
        end

        def folder? = Files.directory?(@folder)

        def line(card)
          head = "- ##{card['number']}: #{card['title']}"
          owner = card['body'].to_s[OWNER, 1]
          owner ? "#{head}, #{owner}" : head
        end
      end
    end
  end
end
