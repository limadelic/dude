require_relative '../../claude/failure/missing'
require 'json'
require_relative '../../claude/job/reader'
require_relative '../../env'
require_relative '../../files'
require_relative '../../claude/agents'
require_relative 'strays'
require_relative 'twin_groups'
require_relative '../../terminal'

module Dude
  module Dudes
    module Lists
      class Twins
        Agents = Claude::Agents
        Reader = Claude::Job::Reader
        Missing = Claude::Failure::Missing

        def initialize(registry)
          @registry = registry
        end

        def run
          rows = Agents.new.rows('--all')
          jobs = Reader.new.call
          Terminal.puts JSON.pretty_generate(
            twins: TwinGroups.new(rows, jobs).call,
            strays: Strays.new(rows, jobs, doms).call
          )
        rescue Missing => e
          Terminal.abort e.message
        end

        private

        def doms
          @registry.doms.values.map do |dom|
            folder(dom['label'])
          end
        end

        def folder(label)
          path = Env.expand(label)
          Files.real(path) || path
        end
      end
    end
  end
end
