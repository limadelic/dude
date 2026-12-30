require_relative '../../../helpers/caller_local'
require_relative '../../../dudes/no_dude'
require_relative '../../../local/block'

module Dude
  module Interface
    module Grammar
      module Entry
        class OwnFork
          CallerLocal = Helpers::CallerLocal
          NoDude = Dudes::NoDude
          NO_SESSION = Local::Block::NO_SESSION

          def initialize(words, suffix, registry)
            @words = words
            @suffix = suffix
            @registry = registry
          end

          def words
            caller = CallerLocal.new(@registry)
            return ['@', *caller.name.split, *@words] if caller.row?

            raise NoDude, hint
          end

          private

          def hint = "#{NO_SESSION}, or type: dude NAME new fork #{@suffix}"
        end
      end
    end
  end
end
