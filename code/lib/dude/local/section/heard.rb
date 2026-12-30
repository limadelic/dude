require_relative 'fork'
require_relative 'writer'
require_relative 'unfork'
require_relative 'rename'

module Dude
  module Local
    module Section
      module Heard
        ALL = {
          fork: Fork, forks: Writer, unfork: Unfork, rename: Rename
        }.freeze
      end
    end
  end
end
