require_relative 'table'

module Dude
  module Filters
    SETS = Table.new(
      'nags' => 'nags/list',
      'loops' => 'loops/list',
      'color' => 'silo/colored'
    )

    VIEWS = Table.new(
      'silo' => 'helpers/check_view',
      'don' => 'helpers/don_view',
      'doms' => 'helpers/doms_command'
    )

    LIST_ONLY = %w[doms]

    def self.sources
      Hash.new { |hash, word| hash[word] = SETS[word].new }
    end
  end
end
