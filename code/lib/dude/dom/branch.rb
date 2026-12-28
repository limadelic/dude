require_relative '../dudes/parentage'

module Dude
  module Dom
    def self.branch = Branch
    def self.parent_of = Branch

    class Branch
      MARK = Dudes::Parentage::MARK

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
