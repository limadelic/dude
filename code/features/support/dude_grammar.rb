require_relative 'claude_stub_helpers'
require_relative 'paint_check'
require 'fileutils'
require 'rbconfig'
require 'timeout'
require 'tmpdir'

module DudeGrammar
  FIXTURES = File.expand_path('../fixtures', __dir__)
  ROOT = File.expand_path('../..', __dir__)
  ANSI = /\e\[[\d;]*m/
  ROSTER = /\A@roster:(.+)\z/
  EXIT = /\Aexit (\d+)\z/
  NEGATIVE = /\A\((.+)\)\z/
  STRUCK = /\A~(.+)\z/
  UNSTRUCK = /\A\(~(.+)\)\z/
  include PaintCheck
  include ClaudeStubHelpers

  def roster_setup(name)
    @home = Dir.mktmpdir('home', DudeGrammar.run_root)
    copy_fixture(name)
    @bin = Dir.mktmpdir('bin', DudeGrammar.run_root)
    write_claude_stub(name)
    write_zshrc
  end

  def copy_fixture(name)
    dir = File.join(FIXTURES, name)
    FileUtils.cp_r(File.join(dir, '.'), @home) if File.directory?(dir)
    write_transcripts(name)
  end

  def write_zshrc(folders = [@bin, File.join(ROOT, 'bin'), ENV.fetch('PATH')])
    path = folders.join(':')
    rc = "export PATH=\"#{path}\"\nalias dude='noglob dude'\n"
    rc = "unset LANG LC_ALL LC_CTYPE\n#{rc}" if @locale_unset
    rc = "export LANG=C\n#{rc}" if @locale_c
    File.write(File.join(@home, '.zshrc'), rc)
  end

  def without_claude
    dirs = ENV.fetch('PATH').split(':')
    dirs = dirs.reject { |dir| File.exist?(File.join(dir, 'claude')) }
    write_zshrc([File.join(ROOT, 'bin'), *dirs])
  end

  def dude_run(args)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    Timeout.timeout(@time_limit) { capture('zsh', '-lic', "dude #{args}") }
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
    return cell_check(first) if EXIT.match?(first) && second.empty?

    negative = first[NEGATIVE, 1]
    return absent_check(negative) if negative && second.empty?
    return paint_check(first, second) if paint?(second)

    line_check(first, second)
  end

  def cell_check(cell)
    return exit_check(cell[EXIT, 1].to_i) if EXIT.match?(cell)
    return unstruck_check(cell[UNSTRUCK, 1]) if UNSTRUCK.match?(cell)
    return absent_check(cell[NEGATIVE, 1]) if NEGATIVE.match?(cell)
    return struck_check(cell[STRUCK, 1]) if STRUCK.match?(cell)

    cell.split.each { |word| present_check(word) }
  end

  def exit_check(code)
    raise "Expected exit #{code}, got #{@status}" unless @status == code
  end

  def absent_check(text)
    raise "Not expected '#{text}' in:\n#{plain}" if plain.include?(text)
  end

  def struck_check(text)
    raise "Expected struck '#{text}' in:\n#{plain}" unless struck?(text)
  end

  def unstruck_check(text)
    raise "Not expected struck '#{text}' in:\n#{plain}" if struck?(text)
  end

  def struck?(text)
    @output.lines.any? { |line| line.include?("\e[9m") && named?(line, text) }
  end

  def present_check(word)
    text = word.gsub('$HOME', File.realpath(@home))
    raise "Expected '#{text}' in:\n#{plain}" unless plain.include?(text)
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
    @run_root ||= File.realpath(Dir.mktmpdir('dude_grammar'))
  end
end

Before do |scenario|
  name = scenario.tags.map { |tag| roster_of(tag.name) }.compact.first
  roster_setup(name) if name
end

def roster_of(tag)
  tag[DudeGrammar::ROSTER, 1]
end
