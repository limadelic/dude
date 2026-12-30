require_relative '../parentage'

module Dude
  module Dudes
    module Dom
      class Branch
        Parentage = Dudes::Parentage
        MARK = Parentage::MARK

        def self.parent(name)
          name.split(MARK, 2).first if fork?(name)
        end

        def self.fork?(name)
          name.include?(MARK)
        end

        def self.fork_named?(name, query)
          fork?(name) && [name, label(name)].any? do |value|
            File.fnmatch(query, value)
          end
        end

        def self.label(name)
          name.split(MARK, 2).last
        end
      end
    end
  end
end
