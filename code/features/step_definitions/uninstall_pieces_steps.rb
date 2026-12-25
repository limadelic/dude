module UninstallPiecesSteps
  RULES = <<~TEXT.freeze
    # Core rules

    - run the tests before a commit

    # Shortcuts

    - tldr: say it again in one line
  TEXT
  CLAUDE_OWN = %r{\A\.claude/(jobs|projects)/}

  def piece_files
    snapshot_home.reject { |rel, _text| rel.match?(CLAUDE_OWN) }
  end
end

World(UninstallPiecesSteps)

Given("a sample home with the user's rules") do
  FileUtils.mkdir_p(trip_folder)
  write_claude_file('CLAUDE.md', UninstallPiecesSteps::RULES)
  write_claude_file('settings.json', "{\n  \"theme\": \"dark\"\n}\n")
  @files_before = piece_files
end

Then('only the gem went in') do
  raise 'no dude command' unless File.exist?(dude_exe)
  raise 'the install changed the home' unless piece_files == @files_before
end

Then('the setup has {string}') do |rel|
  raise "no #{rel}" unless File.file?(claude_file(rel))
end

Then('the settings.json has {string}') do |key|
  raise "no #{key}" unless JSON.parse(trip_settings).key?(key)
end

Then("only the user's files are left") do
  now = piece_files.to_a
  before = @files_before.to_a
  changed = ((now - before) + (before - now)).map(&:first).uniq
  raise "changed: #{changed}\n#{@out}" if changed.any?
end
