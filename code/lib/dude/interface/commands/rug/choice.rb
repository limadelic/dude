require_relative '../../../files'
require_relative '../../../env'

module Dude
  module Interface
    module Commands
      class Rug
        module Choice
          DEFAULT = 'limadelic/dude'

          def self.repo
            data = Files.data(Files.text(Env.rug))
            data.is_a?(Hash) ? data.fetch('repo', DEFAULT) : DEFAULT
          end

          def self.save(repo) = Files.save(Env.rug, { repo: })
        end
      end
    end
  end
end
