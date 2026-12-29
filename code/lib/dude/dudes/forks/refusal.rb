require_relative '../birth/name_taken'
require_relative '../parentage'
require_relative '../birth/transcript_file'

module Dude
  module Dudes
    def self.refusal(...) = Forks.refusal(...)

    module Forks
      def self.refusal(...) = Refusal.new(...)

      class Refusal
        include Birth

        def initialize(dude, name, registry, live)
          @dude = dude
          @name = name
          @registry = registry
          @live = live
        end

        def call
          return "#{@dude.name} is a fork" if fork?
          return "#{@dude.name} has no session" unless session?

          "#{@name} is there already" if taken?
        end

        private

        def fork? = Parentage.new(@registry.roster).fork?(@dude.name)

        def session? = @dude.id && TranscriptFile.new(@dude.id).exist?

        def taken? = NameTaken.new(@name, @registry, @live).call
      end
    end
  end
end
