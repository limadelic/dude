require_relative 'pages'
require_relative 'unit'

module Book
  class Source
    def initialize(docs)
      @docs = docs
    end

    def units
      [preface] + parts.flat_map { |dir| part_units(dir) }
    end

    private

    def preface
      unit('preface', 'preface', File.join(@docs, 'preface.md'))
    end

    def parts
      Dir[File.join(@docs, 'parts', '*')].sort
    end

    def part_units(dir)
      [unit('part', id_of(dir), File.join(dir, 'part.md'))] + patterns(dir)
    end

    def patterns(dir)
      Dir[File.join(dir, '[0-9]*.md')].sort.map do |file|
        unit('pattern', id_of(file), file)
      end
    end

    def unit(kind, id, file)
      Unit.new(kind: kind, id: id, left: true, pages: Pages.from(read(file)))
    end

    def id_of(path)
      File.basename(path, '.md').sub(/\A\d+_/, '')
    end

    def read(file)
      File.read(file, encoding: 'UTF-8')
    end
  end
end
