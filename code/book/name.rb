require 'cgi'

module Book
  class Name
    def initialize(text)
      @lines = text.lines(chomp: true).reject(&:empty?)
    end

    def title
      CGI.escapeHTML(@lines.first.delete_prefix('# '))
    end

    def subtitle
      CGI.escapeHTML(@lines.last)
    end
  end
end
