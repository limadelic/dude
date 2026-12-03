require_relative 'unknown'

module Dude
  module Dom
    class Label
      def initialize(dom)
        @dom = dom
      end

      def call
        label = Dir.glob("#{Dir.home}/dom/#{@dom}*").find do |path|
          dom_entry?(path)
        end
        raise Unknown, "dom error: no ~/dom/#{@dom}*" unless label

        label
      end

      private

      def dom_entry?(path)
        File.basename(path).match?(/\A#{Regexp.escape(@dom)}[^\w.-]+\z/)
      end
    end
  end
end
