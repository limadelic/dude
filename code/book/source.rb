require_relative 'links'
require_relative 'pages'
require_relative 'part_list'
require_relative 'unit'

module Book
  class Source
    def initialize(docs, numbers = {})
      @docs = docs
      @numbers = numbers
    end

    def units
      check_links
      [preface] + parts.flat_map { |dir| part_units(dir) }
    end

    def names
      @names ||= Dir[File.join(@docs, 'parts', '*', '[0-9]*.md')].to_h do |file|
        [name_of(raw(file)), id_of(file)]
      end
    end

    private

    def check_links
      markdown.each { |file| read(file) }
    end

    def markdown
      Dir[File.join(@docs, '**', '*.md')]
    end

    def preface
      unit('preface', 'preface', File.join(@docs, 'preface.md'))
    end

    def parts
      Dir[File.join(@docs, 'parts', '*')].sort
    end

    def part_units(dir)
      part = unit('part', id_of(dir), File.join(dir, 'part.md'))
      patterns = patterns(dir)
      part.pages += PartList.new(patterns, @numbers).pages
      [part] + patterns
    end

    def patterns(dir)
      Dir[File.join(dir, '[0-9]*.md')].sort.map do |file|
        unit('pattern', id_of(file), file)
      end
    end

    def unit(kind, id, file)
      Unit.new(
        kind: kind, id: id, name: name_of(raw(file)), left: true,
        pages: Pages.from(read(file))
      )
    end

    def read(file)
      Links.new(names).apply(raw(file), file)
    end

    def raw(file)
      File.read(file, encoding: 'UTF-8')
    end

    def name_of(text)
      text[/^# (.+)$/, 1]
    end

    def id_of(path)
      name = File.basename(path, '.md').sub(/\A\d+_/, '')
      name.downcase.scan(/[a-z0-9]+/).join('_')
    end
  end
end
