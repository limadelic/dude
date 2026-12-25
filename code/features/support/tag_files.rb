require 'fileutils'

module TagFiles
  PLACES = {
    'settings' => '.claude/settings.json',
    'bar' => '.claude/dude/bar.json'
  }.freeze
  KINDS = [*PLACES.keys, 'hook'].freeze

  def tag_kinds(scenario)
    scenario.tags.map { |tag| tag.name.delete_prefix('@').split(':', 2) }
      .select { |kind, _| KINDS.include?(kind) }
  end

  def tag_files(scenario)
    @hook_input = ''
    tag_kinds(scenario).each { |kind, name| tag_file(kind, name) }
  end

  def tag_file(kind, name)
    source = File.join(DudeGrammar::FIXTURES, kind, "#{name}.json")
    raise "no fixture file #{source}" unless File.exist?(source)

    place(kind, fixture_text(File.read(source)))
  end

  def fixture_text(text)
    text.gsub('$HOME', File.realpath(@home))
      .gsub('$DUDE', File.join(DudeGrammar::ROOT, 'bin', 'dude'))
  end

  def place(kind, text)
    return @hook_input = text if kind == 'hook'

    place_file(PLACES[kind], text)
  end

  def place_file(rel, text)
    path = File.join(@home, rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end
end
