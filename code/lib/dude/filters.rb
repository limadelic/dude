require_relative 'table'

module Dude
  module Filters
    SETS = Table.new(
      'nags' => 'nags/list',
      'loops' => 'loops/list',
      'color' => 'silo/colored'
    )

    def self.sources
      Hash.new { |hash, word| hash[word] = SETS[word].new }
    end
  end
end
