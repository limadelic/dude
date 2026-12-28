require_relative 'table'

module Dude
  def self.filters = Filters

  module Filters
    def self.named = NAMED
    def self.sets = SETS
    def self.views = VIEWS
    def self.filter(...) = Filter.new(...)

    NAMED = '@'

    Filter = Struct.new(:kind, :name, :minus) do
      def minus? = minus

      def plain = self.class.new(kind, name, false)
    end

    SETS = Table.new(
      'nags' => 'loops/nag_list',
      'loops' => 'loops/list',
      'color' => 'dudes/lists/colored'
    )

    VIEWS = Table.new(
      NAMED => 'helpers/views/check_view',
      'don' => 'helpers/views/don_view',
      'doms' => 'helpers/views/doms_command',
      'dons' => 'helpers/views/dons_view'
    )

    def self.sources
      Hash.new { |hash, word| hash[word] = SETS[word].new }
    end

    def self.rm?(filters, rest) =
      rest.first == 'rm' && filters.any? { |text| SETS.key?(text) }
  end
end
