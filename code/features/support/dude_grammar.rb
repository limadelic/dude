require_relative 'claude/claude_modes'
require_relative 'claude/claude_stub_helpers'
require_relative 'run/command_run'
require_relative 'checks/compare_rules'
require_relative 'checks/paint_check'
require_relative 'tag_files'
require 'fileutils'
require 'rbconfig'
require 'timeout'
require 'tmpdir'

module DudeGrammar
  FIXTURES = File.expand_path('../fixtures', __dir__)
  ROOT = File.expand_path('../..', __dir__)

  GROUPS = %w[roster homes state hook bar off jobs pomo settings].freeze

  def self.fixture(*places)
    hits = places.flat_map { |place| Dir.glob("#{FIXTURES}/#{place}") }
    raise "two fixtures: #{hits.join(', ')}" if hits.size > 1

    hits.first
  end

  def self.roster_json(name, kind)
    file = "#{name}.#{kind}.json"
    fixture(file, "roster/*/#{file}")
  end

  def self.home(name)
    old = GROUPS.include?(name) ? [] : [name]
    fixture(*old, "homes/#{name}")
  end

  ANSI = /\e\[[\d;]*m/
  ROSTER = /\A@roster:(.+)\z/
  CLAUDE = /\A@claude:(.+)\z/
  DUDE = /\A@dude:(.+)\z/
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
    dir = DudeGrammar.home(name)
    check_roster(name, dir)
    FileUtils.cp_r(File.join(dir, '.'), @home) if dir && File.directory?(dir)
    home_roster
    write_transcripts(name)
  end

  def check_roster(name, dir)
    return if dir || name == NO_ROSTER || json_roster?(name)

    raise "no fixture for roster #{name}"
  end

  def json_roster?(name)
    DudeGrammar.roster_json(name, 'agents') ||
      DudeGrammar.roster_json(name, 'live')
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

  def struck_check(text)
    raise "Expected struck '#{text}' in:\n#{plain}" unless struck?(text)
  end

  def struck?(text)
    @output.lines.any? { |line| struck_line?(line) && named?(line, text) }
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
