require_relative '../../../dudes/parentage'

module Dude
  module Interface
    module Grammar
      module Names
        class ListedName
          MARK = Dudes::Parentage::MARK

          def initialize(names)
            @names = names
          end

          def named?(name)
            @names.any? { |listed| same?(listed, name) }
          end

          def same?(listed, name)
            listed == name || listed.end_with?("#{MARK}#{name}")
          end
        end
      end
    end
  end
end
