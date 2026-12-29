require_relative '../../dom/don_name'
require_relative '../../dom/store'
require_relative '../parentage'
require_relative '../sleep/parked'

module Dude
  module Dudes
    module Lists
      class Dons
        include Dom

        INDENT = '  '

        def initialize(
          registry, parked, parentage,
          names = ->(name) { DonName.new(name, registry).call }
        )
          @registry = registry
          @parked = parked
          @parentage = parentage
          @names = names
        end

        def don(dom) = @names.call(dom['name'])

        def lines(doms, rows, colors, name, kept)
          doms.select { |dom| name.nil? || dom['name'] == name }
            .select { |dom| kept.call(don(dom), dom['name']) }
            .filter_map { |dom| line(dom, rows, colors) }.join("\n")
        end

        def gone?(roster, name, rows)
          roster.key?(name) && @parentage.fork?(name) &&
            rows.none? { |row| row['name'] == name } &&
            !@parked.read.key?(name)
        end

        private

        def line(dom, rows, colors)
          name = don(dom)
          return if @registry.removed.include?(name)
          return if gone?(@registry.roster, name, rows)

          Store.header(dom, row(name, rows, colors))
        end

        def row(name, rows, colors)
          live = rows.find { |item| item['name'] == name }
          data = @registry.roster.fetch(name, {})
          colors.roster_line(name, data, live).delete_prefix(INDENT)
        end
      end
    end
  end
end
