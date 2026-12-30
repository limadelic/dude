require 'pathname'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Start
    module Commit
      class Bundle
        def prefix
          gemfile? ? %w[bundle exec] : []
        end

        private

        def gemfile?
          dirs = Pathname.new(Env.here).ascend
          dirs.any? { |dir| Files.file?(dir.join('Gemfile')) }
        end
      end
    end
  end
end
