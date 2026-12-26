require_relative '../helpers/cli'
require_relative '../dudes/claude/missing'
require_relative '../helpers/targets'
require_relative '../name'
require_relative 'failed'
require_relative '../transcript/dude_registry'
require_relative 'read_shapes'
require_relative 'reject'

module Dude
  module Guide
    module Named
      private

      def refuse(text) = raise(Reject.new(422, text))

      def asked
        yield
      rescue Dudes::Claude::Missing, SystemExit => e
        refuse("#{e.message}\n")
      rescue Dudes::Claude::Failed => e
        raise Failed, "failed: #{name}: #{e.message}\n"
      end

      def name
        return @name if defined?(@name)

        @name = one_name
      end

      def one_name
        rest = @words - [verb]
        return 'dude' if rest.empty? && @words.size == 1
        return unless @words.count(verb) == 1 && rest.size == 1

        rest[0] if fits?(rest[0])
      end

      def fits?(word)
        Name::SINGLE.match?(word) && !ReadShapes.reserved.include?(word)
      end

      def target
        Helpers::Cli.checked(@words, registry)
        Helpers::Targets.new(['@', name], registry, takeover: false).call.first
      end

      def registry = Transcript::DudeRegistry.new.tap(&:load)
    end
  end
end
