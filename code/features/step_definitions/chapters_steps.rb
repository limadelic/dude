module ChaptersSteps
  RULES = <<~TEXT.freeze
    # Core rules

    - run the tests before a commit

    # Shortcuts

    - tldr: say it again in one line
  TEXT
  CLAUDE_OWN = %r{\A\.claude/(jobs|projects)/}

  def chapter_files
    snapshot_home.reject { |rel, _text| rel.match?(CLAUDE_OWN) }
  end
end

World(ChaptersSteps)

Given("a sample home with the reader's rules") do
  FileUtils.mkdir_p(video1_folder)
  write_claude_file('CLAUDE.md', ChaptersSteps::RULES)
  write_claude_file('settings.json', "{\n  \"theme\": \"dark\"\n}\n")
  @chapter_before = chapter_files
end

Then('only the gem went in') do
  raise 'no dude command' unless File.exist?(dude_exe)
  raise 'the install changed the home' unless chapter_files == @chapter_before
end

Then('the setup has {string}') do |rel|
  raise "no #{rel}" unless File.file?(claude_file(rel))
end

Then('the settings.json has {string}') do |key|
  raise "no #{key}" unless JSON.parse(video1_settings).key?(key)
end

Then("only the reader's files are left") do
  now = chapter_files.to_a
  before = @chapter_before.to_a
  changed = ((now - before) + (before - now)).map(&:first).uniq
  raise "changed: #{changed}\n#{@out}" if changed.any?
end
