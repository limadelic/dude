require 'bundler'
require 'digest'
require 'fileutils'
require 'open3'
require 'rbconfig'
require 'tmpdir'

module DudeGrammar
  FIXTURES = File.expand_path('../fixtures', __dir__)
  ROOT = File.expand_path('../..', __dir__)
  ANSI = /\e\[[\d;]*m/
  ROSTER = /\A@roster:(.+)\z/
  EXIT = /\Aexit (\d+)\z/
  NEGATIVE = /\A\((.+)\)\z/

  module ClaudeStub
    def write_claude_stub(name)
      write_bin('all.json', fixture_json(name, 'agents').gsub('$HOME', @home))
      write_bin('live.json', fixture_json(name, 'live') || '[]')
      write_bin('claude', claude_stub, 0o755)
    end

    def write_bin(file, text, mode = 0o644)
      path = File.join(@bin, file)
      File.write(path, text)
      File.chmod(mode, path)
    end

    def fixture_json(name, kind)
      path = File.join(FIXTURES, "#{name}.#{kind}.json")
      File.read(path) if File.exist?(path)
    end

    def claude_stub
      <<~SH
        #!/bin/sh
        case "$*" in
          "agents --all --json") cat '#{File.join(@bin, 'all.json')}' ;;
          "agents --json") cat '#{File.join(@bin, 'live.json')}' ;;
          *) echo '[]' ;;
        esac
      SH
    end
  end

  include ClaudeStub

  def roster_setup(name)
    @home = Dir.mktmpdir('home', DudeGrammar.run_root)
    FileUtils.cp_r(File.join(FIXTURES, name, '.'), @home)
    @bin = Dir.mktmpdir('bin', DudeGrammar.run_root)
    write_claude_stub(name)
    write_zshrc
  end

  def write_zshrc
    path = [@bin, Gem.default_bindir, ENV.fetch('PATH')].join(':')
    rc = "export PATH=\"#{path}\"\nalias dude='noglob dude'\n"
    File.write(File.join(@home, '.zshrc'), rc)
  end

  def dude_run(args)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    env = { 'HOME' => @home }
    @output, status = Open3.capture2e(env, 'zsh', '-lic', "dude #{args}")
    @status = status.exitstatus
  end

  def screen_check(table)
    table.raw.each { |row| row_check(row.map(&:strip)) }
  end

  def row_check(row)
    case row.size
    when 1 then cell_check(row[0])
    when 2 then pair_check(row[0], row[1])
    else raise "Expected 1 or 2 columns, got #{row.size}: #{row.inspect}"
    end
  end

  def pair_check(first, second)
    negative = first[NEGATIVE, 1]
    return absent_check(negative) if negative && second.empty?

    line_check(first, second)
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

  def line_check(marker, text)
    found = plain.lines.any? { |line| line_match?(line, marker, text) }
    raise "Expected '#{marker}' with '#{text}' in:\n#{plain}" unless found
  end

  def line_match?(line, marker, text)
    folded = line.strip.downcase
    folded.include?(marker.downcase) && folded.include?(text.downcase)
  end

  def plain
    @output.gsub(ANSI, '')
  end

  def self.run_root
    @run_root ||= Dir.mktmpdir('dude_grammar')
  end

  def self.check_install!
    built = installed_root && digest(installed_root)
    tree = digest(ROOT)
    raise stale_message(built, tree) unless built == tree
  end

  def self.stale_message(built, tree)
    "stale dude (#{built || 'no gem'} vs #{tree}), run rake install"
  end

  def self.installed_root
    out, status = Bundler.with_unbundled_env do
      Open3.capture2(RbConfig.ruby, '-e', "print Gem::Specification.find_by_name('dude').gem_dir")
    end
    out if status.success?
  end

  def self.digest(root)
    files = Dir.glob(%w[lib/**/*.{rb,json} bin/*], base: root).sort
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
