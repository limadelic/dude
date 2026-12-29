require_relative '../../dom/jobs/move'
require_relative '../../dom/jobs/sort'
require_relative '../../loops/agents'
require_relative '../aside'
require_relative '../choice'
require_relative '../home'
require_relative '../paint'
require_relative '../roster'
require_relative 'jobs'
require_relative 'start'
require_relative 'transcript_wait'

module Dude
  module Dudes
    module Birth
      class Kit
        Agents = Loops::Agents

        Move = Dom::Jobs::Move
        Sort = Dom::Jobs::Sort

        def initialize(registry)
          @registry = registry
        end

        def choice(dom, folder)
          live = Agents.new.rows('--all')
          Choice.new(@registry, live, dom, folder)
        end

        def aside(name) = Aside.new(name, @registry).call

        def home(folder, dom, name) = Home.new(folder, dom, name)

        def jobs(name) = Jobs.new(name)

        def start(name, folder, path) = Start.new(name, folder, path).call

        def add(name, row) = Roster.new.add('dudes', name, row)

        def claim(name, row) = Roster.new.claim('dudes', name, row)

        def drop(name) = Roster.new.drop('dudes', name)

        def written?(id) = TranscriptWait.new(id).call

        def paint(id, color) = Paint.new(id, color).call

        def place(dom, name)
          Move.new(dom, name).call
          Sort.new(dom).call
        end
      end
    end
  end
end
