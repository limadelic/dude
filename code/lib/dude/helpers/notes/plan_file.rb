require_relative '../../local/body'
require_relative '../../local/resolver'

module Dude
  module Helpers
    module Notes
      class PlanFile
        include Local

        def initialize(owner, id)
          @owner = owner
          @id = id
        end

        def path
          line = plans.find { _1.start_with?("- #{@id}: ") }
          line && File.expand_path(path_of(line), folder)
        end

        private

        def path_of(line)
          line.delete_prefix("- #{@id}: ").rpartition(', ').last.strip
        end

        def folder = File.dirname(Resolver.path_of(@owner))

        def plans
          Body.new(Resolver.path_of(@owner), 'plans').lines
        end
      end
    end
  end
end
