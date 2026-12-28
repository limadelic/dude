require_relative 'creation'

module Dude
  module Dom
    def self.fork_maker(...) = ForkCreation.new(...)

    class ForkCreation < Creation
      def initialize(name, registry, *)
        super(name, Store.icon(name, registry.doms), registry, *)
      end

      private

      def links = [[parent, File.basename(label)]]

      def row
        {
          'label' => label, 'path' => parent_dom['path'], 'parent' => parent
        }
      end

      def label = "~/dom/#{@name}"

      def parent = Store.parent(@name)

      def parent_dom = @registry.doms[parent]
    end
  end
end
