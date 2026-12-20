require_relative 'creation'
require_relative '../silo/parentage'

module Dude
  module Dom
    class ForkCreation < Creation
      def initialize(name, registry)
        super(name, nil, registry)
      end

      private

      def links = [[parent, File.basename(label)]]

      def row
        {
          'label' => label, 'path' => parent_dom['path'], 'parent' => parent
        }
      end

      def label = "#{parent_dom['label']}⑂#{suffix}"

      def parent = Store.parent(@name)

      def parent_dom = @registry.doms[parent]

      def suffix = @name.split(Silo::Parentage::MARK, 2).last
    end
  end
end
