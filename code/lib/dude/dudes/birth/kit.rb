require_relative '../dom/jobs/move'
require_relative '../dom/jobs/sort'
require_relative '../../claude/agents'
require_relative '../moves/aside'
require_relative 'choice'
require_relative '../paint'
require_relative '../parentage'
require_relative '../roster'
require_relative '../sleep/parked'
require_relative '../moves/trash/bin'
require_relative 'start'
require_relative 'transcript_wait'

module Dude
  module Dudes
    module Birth
      class Kit
        include Dom::Jobs
        Aside = Dudes::Moves::Aside
        Agents = Claude::Agents
        Parentage = Dudes::Parentage
        Parked = Sleep::Parked
        Bin = Dudes::Moves::Trash::Bin

        def initialize(registry)
          @registry = registry
        end

        def choice(dom, folder)
          live = Agents.new.rows('--all')
          Choice.new(@registry, live, dom, folder)
        end

        def aside(name) = Aside.new(name, @registry).call

        def trash(name)
          Bin.new(name, @registry.removed_rows.dig(name, 'id')).call
        end

        def start(name, folder, path) = Start.new(name, folder, path).call

        def add(name, row) = Roster.new.add('dudes', name, row)

        def claim(name, row) = Roster.new.claim('dudes', name, row)

        def drop(name) = Roster.new.drop('dudes', name)

        def written?(id) = TranscriptWait.new(id).call

        def paint(id, color) = Paint.new(id, color).call

        def idol_color(name)
          idol = Parentage.new(@registry.roster).idol_of(name)
          return unless idol

          Paint.job_of(@registry.roster.dig(idol, 'id'))&.dig(:color) ||
            Parked.new.read.dig(idol, 'color')
        end

        def place(dom, name)
          Move.new(dom, name).call
          Sort.new(dom).call
        end
      end
    end
  end
end
