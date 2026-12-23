require 'json'

module Book
  class Banner
    def initialize(file)
      @letters = JSON.parse(File.read(file, encoding: 'UTF-8'))
    end

    def of(title)
      words = title.upcase.tr('’', "'").split
      rows = words.slice_when { |a, b| a.length + b.length > 9 }
      rows.map { |row| draw(row.join(' ')) }.join("\n")
    end

    private

    def draw(text)
      shapes = text.chars.filter_map { |char| @letters[char] }
      shapes.transpose.map { |row| row.join.rstrip }.join("\n")
    end
  end
end
