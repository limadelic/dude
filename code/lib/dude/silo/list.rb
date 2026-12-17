require_relative '../transcript/silo_registry'
require_relative '../dom/list'

module Dude
  module Silo
    class List
      FORK_MARK = ' ⑂ '

      def initialize(registry = Transcript::SiloRegistry.new)
        @registry = registry
      end

      def call
        @registry.load
        dom_lines = Dom::List.new(@registry).call.lines.map(&:chomp)
        @registry.doms.keys.zip(dom_lines).flat_map do |dom, line|
          [line, *silo_lines(dom)]
        end.join("\n")
      end

      private

      def silo_lines(dom)
        roster_names.select { |name| silo_of?(name, dom) }
          .reject { |name| attached_fork?(name) }
          .flat_map { |name| [row(name, 2), *fork_rows(name)] }
      end

      def fork_rows(parent)
        roster_names.select { |name| fork_of?(name, parent) }
          .map { |name| row(name, 4) }
      end

      def row(name, indent)
        role = @registry.roster[name]['role']
        ' ' * indent + [name, role].compact.join('  ')
      end

      def roster_names
        @registry.roster.keys
      end

      def silo_of?(name, dom)
        @registry.roster[name]['dom'] == dom
      end

      def fork?(name)
        name.include?(FORK_MARK)
      end

      def parent_of(name)
        name.split(FORK_MARK).first
      end

      def fork_of?(name, parent)
        fork?(name) && parent_of(name) == parent
      end

      def attached_fork?(name)
        fork?(name) && @registry.roster.key?(parent_of(name))
      end
    end
  end
end
