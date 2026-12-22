module RuboCop
  module Cop
    module Dude
      class OneClassPerFile < RuboCop::Cop::Base
        MSG = 'One class or module per file.'

        def on_new_investigation
          definitions = processed_source.ast.each_node(:class, :module)
          definitions.reject { |node| namespace?(node) }.drop(1).each do |node|
            add_offense(node.loc.name, message: MSG)
          end
        end

        private

        def namespace?(node)
          return false if node.body.nil?
          return false if node.class_type? && node.parent_class

          children(node.body).all? { |child| definition?(child) }
        end

        def definition?(child)
          child.class_type? || child.module_type?
        end

        def children(body)
          body.begin_type? ? body.children : [body]
        end
      end
    end
  end
end
