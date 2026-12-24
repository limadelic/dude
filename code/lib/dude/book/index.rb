require 'yaml'

module Dude
  module Book
    class Index
      FILE = File.join(__dir__, 'index.yml')

      def self.call(tty = $stdout.tty?)
        new(YAML.load_file(FILE), tty).call
      end

      def initialize(data, tty)
        @data = data
        @tty = tty
      end

      def call = lines(@data, 0).join("\n")

      private

      def lines(nodes, depth)
        nodes.flat_map { |node| entry(node, depth) }
      end

      def entry(node, depth)
        title, children = node.is_a?(Hash) ? node.first : [node, []]
        text = style(title, bold?(node, depth))
        ["#{'  ' * depth}- #{text}", *lines(children, depth + 1)]
      end

      def bold?(node, depth) = depth.zero? || node.is_a?(Hash)

      def style(title, bold)
        bold && @tty ? "\e[1m#{title}\e[0m" : title
      end
    end
  end
end
