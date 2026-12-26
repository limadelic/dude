require_relative 'table'
require_relative 'grammar/sentence'

module Dude
  module Filters
    SETS = Table.new(
      'nags' => 'loops/nag_list',
      'loops' => 'loops/list',
      'color' => 'dudes/lists/colored'
    )

    VIEWS = Table.new(
      Grammar::Sentence::NAMED => 'helpers/views/check_view',
      'don' => 'helpers/views/don_view',
      'doms' => 'helpers/views/doms_command',
      'dons' => 'helpers/views/dons_view'
    )

    LIST_ONLY = %w[doms dons]

    def self.sources
      Hash.new { |hash, word| hash[word] = SETS[word].new }
    end

    def self.rm?(filters, rest) =
      rest.first == 'rm' && filters.any? { |text| SETS.key?(text) }
  end
end
