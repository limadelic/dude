require_relative 'table'

module Dude
  module Interface
    module Filters
      NAMED = '@'

      Filter = Struct.new(:kind, :name, :minus) do
        def minus? = minus

        def plain = self.class.new(kind, name, false)
      end

      SETS = Table.new(
        'nags' => 'dudes/talk/loops/nag_list',
        'loops' => 'dudes/talk/loops/list',
        'color' => 'dudes/lists/colored'
      )

      VIEWS = Table.new(
        NAMED => 'interface/commands/views/check_view',
        'don' => 'interface/commands/views/don_view',
        'doms' => 'interface/commands/views/doms_command',
        'dons' => 'interface/commands/views/dons_view'
      )

      def self.sources
        Hash.new { |hash, word| hash[word] = SETS[word].new }
      end

      def self.rm?(filters, rest) =
        rest.first == 'rm' && filters.any? { |text| SETS.key?(text) }
    end
  end
end
