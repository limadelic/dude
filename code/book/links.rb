require 'erb'

module Book
  class Links
    PATTERN = /^(?:~~~|```).*?^(?:~~~|```)|\[\[[^\]\n]+\]\]/m

    def initialize(names)
      @names = names
    end

    def apply(text, file)
      text.gsub(PATTERN) do |match|
        match.start_with?('[[') ? link(match[2..-3], file) : match
      end
    end

    private

    def link(name, file)
      id = @names.fetch(name) { raise "unknown pattern [[#{name}]] in #{file}" }
      %(<a href="##{id}">#{ERB::Util.html_escape(name)}</a>)
    end
  end
end
