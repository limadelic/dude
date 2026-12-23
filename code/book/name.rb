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
      CGI.escapeHTML(@lines[1].to_s)
    end

    def full
      "#{title} #{subtitle}"
    end

    def by
      CGI.escapeHTML(@lines[2].to_s)
    end
  end
end
