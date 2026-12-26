require_relative 'table'
require_relative 'sentence'

module Dude
  module Filters
    SETS = Table.new(
      'nags' => 'nags/list',
      'loops' => 'loops/list',
      'color' => 'dudes/colored'
    )

    VIEWS = Table.new(
      Sentence::NAMED => 'helpers/check_view',
      'don' => 'helpers/don_view',
      'doms' => 'helpers/doms_command',
      'dons' => 'helpers/dons_view'
    )

    LIST_ONLY = %w[doms dons]

    def self.sources
      Hash.new { |hash, word| hash[word] = SETS[word].new }
    end

    def self.rm?(filters, rest) =
      rest.first == 'rm' && filters.any? { |text| SETS.key?(text) }
  end
end
