require_relative '../dudes/fork_creation'
require_relative '../dudes/name_taken'
require_relative '../dudes/parentage'
require_relative '../dudes/transcript_file'
require_relative '../loops/agents'

module Dude
  module Helpers
    class NewForks
      def initialize(dudes, suffix, registry)
        @dudes = dudes
        @suffix = suffix
        @registry = registry
        @live = Loops::Agents.new.rows('--all')
      end

      def call = @dudes.reject { |dude| fork(dude) }

      private

      def fork(dude)
        name = "#{dude.name} ⑂ #{@suffix}"
        return refuse(dude) if parentage.fork?(dude.name)
        return no_session(dude) unless session?(dude)
        return taken(name) if taken?(name)

        Dude::Dudes::ForkCreation.new(dude, @suffix, @registry).call
      end

      def taken?(name)
        Dude::Dudes::NameTaken.new(name, @registry, @live).call
      end

      def taken(name)
        warn "failed: #{name} is there already"
        false
      end

      def refuse(dude)
        warn "failed: #{dude.name} is a fork"
        false
      end

      def session?(dude)
        dude.id && Dude::Dudes::TranscriptFile.new(dude.id).exist?
      end

      def no_session(dude)
        warn "failed: no session: #{dude.name}"
        false
      end

      def parentage = Dude::Dudes::Parentage.new(@registry.roster)
    end
  end
end
