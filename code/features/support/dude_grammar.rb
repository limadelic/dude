require_relative 'claude_modes'
require_relative 'claude_stub_helpers'
require_relative 'command_run'
require_relative 'compare_rules'
require_relative 'paint_check'
require_relative 'tag_files'
require 'fileutils'
require 'rbconfig'
require 'timeout'
require 'tmpdir'

module DudeGrammar
  FIXTURES = File.expand_path('../fixtures', __dir__)
  ROOT = File.expand_path('../..', __dir__)
  ANSI = /\e\[[\d;]*m/
  ROSTER = /\A@roster:(.+)\z/
  CLAUDE = /\A@claude:(.+)\z/
  DUDE = /\A@dude:(.+)\z/
  NEGATIVE = /\A\((.+)\)\z/
  STRUCK = /\A~(?!\/)(.+)\z/
  UNSTRUCK = /\A\(~(.+)\)\z/
  NO_ROSTER = 'none'
  include PaintCheck
  include ClaudeStubHelpers
  include ClaudeModes
  include CommandRun
  include CompareRules
  include TagFiles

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
    home_roster
    write_transcripts(name)
  end

  def home_roster
    path = File.join(@home, '.claude', 'dude', 'roster.json')
    File.write(path, File.read(path).gsub('$HOME', @home)) if File.file?(path)
  end

  def write_zshrc(folders = [@bin, File.join(ROOT, 'bin'), ENV.fetch('PATH')])
    path = folders.join(':')
    rc = "export PATH=\"#{path}\"\nalias dude='noglob dude'\n"
    File.write(File.join(@home, '.zshrc'), rc)
  end

  def without_claude
    dirs = ENV.fetch('PATH').split(':')
    dirs = dirs.reject { |dir| File.exist?(File.join(dir, 'claude')) }
    write_zshrc([File.join(ROOT, 'bin'), *dirs])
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
    return paint_check(first, second) if paint?(second)

    line_check(first, second)
  end

  def cell_check(cell)
    return unstruck_check(cell[UNSTRUCK, 1]) if UNSTRUCK.match?(cell)
    return absent_check(cell[NEGATIVE, 1]) if NEGATIVE.match?(cell)
    return struck_check(cell[STRUCK, 1]) if STRUCK.match?(cell)

    cell.split.each { |word| present_check(word) }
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
    @output.lines.any? { |line| struck_line?(line) && named?(line, text) }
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
  name = scenario.tags.map { |tag| roster_of(tag.name) }.compact.last
  mode = claude_mode_of(scenario)
  caller_name = dude_name_of(scenario)
  needs_home = mode || caller_name || tag_kinds(scenario).any?
  roster = name || (DudeGrammar::NO_ROSTER if needs_home)
  roster_setup(roster) if roster
  @old_rows = old_rows?(scenario.location.file)
  tag_files(scenario)
  set_claude_mode(mode) if mode
  @session_id = caller_session(caller_name) if caller_name
end

After { stop_pomo_timer if @home }

def roster_of(tag)
  tag[DudeGrammar::ROSTER, 1]
end

def claude_mode_of(scenario)
  scenario.tags.map { |tag| tag.name[DudeGrammar::CLAUDE, 1] }.compact.last
end

def dude_name_of(scenario)
  scenario.tags.map { |tag| tag.name[DudeGrammar::DUDE, 1] }.compact.last
end
