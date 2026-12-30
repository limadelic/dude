require_relative '../../claude/failure/missing'
require 'json'
require_relative '../../helpers/registry'
require_relative '../../claude/job/reader'
require_relative '../../uninstall/real_path'
require_relative '../../claude/agents'
require_relative 'strays'
require_relative 'twin_groups'
require_relative '../../terminal'

module Dude
  module Dudes
    module Lists
      class Twins
        include Helpers
        RealPath = Uninstall::RealPath
        Agents = Claude::Agents
        LOADED = Registry::LOADED
        Reader = Claude::Job::Reader
        Missing = Claude::Failure::Missing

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
          LOADED.doms.values.map do |dom|
            folder(dom['label'])
          end
        end

        def folder(label)
          path = File.expand_path(label)
          RealPath.folder(path)
        end
      end
    end
  end
end
