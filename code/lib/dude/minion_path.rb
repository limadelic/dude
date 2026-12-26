module Dude
  class MinionPath
    PICTURES = %w[.png .jpg .jpeg .gif .webp].freeze
    FOLDERS = %w[plans skills commands].freeze

    def initialize(path)
      @path = path
    end

    def free?
      return false unless @path.is_a?(String) && !picture? && !agent?

      claude_file? || claude_folder?
    end

    private

    def picture?
      PICTURES.include?(File.extname(@path).downcase)
    end

    def agent?
      File.dirname(@path).end_with?('/agents')
    end

    def claude_file?
      File.basename(@path).match?(/\ACLAUDE(\.[\w.-]+)?\.md\z/)
    end

    def claude_folder?
      parts = @path.split('/')
      parts.include?('.claude') && parts.intersect?(FOLDERS)
    end
  end
end
