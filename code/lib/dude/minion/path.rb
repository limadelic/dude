require_relative '../files'

module Dude
  class Minion
    class Path
      PICTURES = %w[.png .jpg .jpeg .gif .webp].freeze
      FOLDERS = %w[plans skills commands].freeze

      def initialize(path, cwd, disk = Files)
        @path = path
        @cwd = cwd
        @disk = disk
      end

      def free?
        return false unless @path.is_a?(String)

        [expanded, real].any? { free_path?(_1) }
      end

      def picture? = picture_path?(@path.to_s)

      private

      def expanded
        File.expand_path(@path, @cwd)
      end

      def real
        @disk.realdirpath(expanded)
      rescue SystemCallError
        expanded
      end

      def free_path?(path)
        !picture_path?(path) && !agent?(path) &&
          (claude_file?(path) || in_claude?(path))
      end

      def picture_path?(path)
        PICTURES.include?(File.extname(path).downcase)
      end

      def agent?(path)
        File.dirname(path).end_with?('/agents')
      end

      def claude_file?(path)
        File.basename(path).match?(/\ACLAUDE(\.local(\.[\w.-]+)?)?\.md\z/)
      end

      def in_claude?(path)
        pairs = path.split('/').each_cons(2)
        pairs.any? { |dir, below| dir == '.claude' && FOLDERS.include?(below) }
      end
    end
  end
end
