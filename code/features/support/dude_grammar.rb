require 'digest'
require 'fileutils'
require 'open3'
require 'tmpdir'

module DudeGrammar
  FIXTURES = File.expand_path('../fixtures', __dir__)
  LIB = File.expand_path('../../lib', __dir__)
  ANSI = /\e\[[\d;]*m/
  ROSTER = /\A@roster:(.+)\z/
  EXIT = /\Aexit (\d+)\z/
  NEGATIVE = /\A\((.+)\)\z/

  def roster_setup(name)
    @home = Dir.mktmpdir('dude_home')
    FileUtils.cp_r(File.join(FIXTURES, name, '.'), @home)
    @bin = Dir.mktmpdir('dude_bin')
    write_claude_stub(name)
    write_zshrc
  end

  def write_claude_stub(name)
    path = File.join(@bin, 'claude')
    File.write(path, claude_stub(File.join(FIXTURES, "#{name}.agents.json")))
    File.chmod(0o755, path)
  end

  def claude_stub(agents)
    <<~SH
      #!/bin/sh
      if [ "$*" = "agents --all --json" ]; then cat '#{agents}'; else echo '[]'; fi
    SH
  end

  def write_zshrc
    path = [@bin, Gem.default_bindir, ENV.fetch('PATH')].join(':')
    rc = "export PATH=\"#{path}\"\nalias dude='noglob dude'\n"
    File.write(File.join(@home, '.zshrc'), rc)
  end

  def dude_run(args)
    env = { 'HOME' => @home }
    @output, status = Open3.capture2e(env, 'zsh', '-lic', "dude #{args}")
    @status = status.exitstatus
  end

  def screen_check(table)
    table.raw.each { |row| row_check(row.map(&:strip)) }
  end

  def row_check(row)
    return cell_check(row[0]) if row.size == 1

    line_check(row[0], row[1])
  end

  def cell_check(cell)
    return exit_check(cell[EXIT, 1].to_i) if EXIT.match?(cell)
    return absent_check(cell[NEGATIVE, 1]) if NEGATIVE.match?(cell)

    cell.split.each { |word| present_check(word) }
  end

  def exit_check(code)
    raise "Expected exit #{code}, got #{@status}" unless @status == code
  end

  def absent_check(text)
    raise "Not expected '#{text}' in:\n#{plain}" if plain.include?(text)
  end

  def present_check(word)
    raise "Expected '#{word}' in:\n#{plain}" unless plain.include?(word)
  end

  def line_check(prefix, text)
    found = plain.lines.any? { |line| line_match?(line, prefix, text) }
    raise "Expected '#{prefix}' with '#{text}' in:\n#{plain}" unless found
  end

  def line_match?(line, prefix, text)
    line.strip.start_with?(prefix) && line.include?(text)
  end

  def plain
    @output.gsub(ANSI, '')
  end

  def self.check_install!
    built = digest(installed_lib)
    tree = digest(LIB)
    return if built == tree

    raise stale_message(built, tree)
  end

  def self.stale_message(built, tree)
    "installed dude is stale (#{built} vs tree #{tree}), run rake install"
  end

  def self.installed_lib
    bin = File.realpath(File.join(Gem.default_bindir, 'dude'))
    Dir.glob(File.join(File.dirname(bin), '..', 'gems', 'dude-*', 'lib')).max
  end

  def self.digest(root)
    files = Dir.glob('**/*.{rb,json}', base: root).sort
    Digest::SHA256.hexdigest(files.map { |f| file_part(root, f) }.join)
  end

  def self.file_part(root, file)
    "#{file}\0#{File.read(File.join(root, file))}"
  end
end

BeforeAll do
  DudeGrammar.check_install!
end

Before do |scenario|
  name = scenario.tags.map { |tag| roster_of(tag.name) }.compact.first
  roster_setup(name) if name
end

def roster_of(tag)
  tag[DudeGrammar::ROSTER, 1]
end
