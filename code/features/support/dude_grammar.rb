require_relative 'claude/claude_modes'
require_relative 'claude/claude_stub_helpers'
require_relative 'claude/gem_modes'
require_relative 'run/constants'
require_relative 'tag/patterns'
require_relative 'tag/scenario_tags'
require_relative 'run/command_run'
require_relative 'run/compare_rules'
require_relative 'run/paint_check'
require_relative 'tag/tag_files'
require_relative 'xvcd_stub'
require 'fileutils'
require 'json'
require 'rbconfig'
require 'timeout'
require 'tmpdir'

module DudeGrammar
  FIXTURES = File.expand_path('fixtures', __dir__)

  def self.fixture(*places)
    hits = places.flat_map { |place| Dir.glob("#{FIXTURES}/#{place}") }
    raise "two fixtures: #{hits.join(', ')}" if hits.size > 1

    hits.first
  end

  def self.roster_json(name, kind)
    fixture("roster/#{kind}/*/#{name}.json", "roster/#{kind}/*/*/#{name}.json")
  end

  def self.home(name)
    fixture("homes/*/#{name}", "homes/*/*/#{name}")
  end

  include Constants
  include Patterns
  include PaintCheck
  include ClaudeStubHelpers
  include ClaudeModes
  include GemModes
  include CommandRun
  include CompareRules
  include TagFiles
  include XvcdStub
  include ScenarioTags

  def roster_setup(name)
    @home = Dir.mktmpdir('home', DudeGrammar.run_root)
    copy_fixture(name)
    link_doms
    setup_bin(name)
  end

  def setup_bin(name)
    @bin = Dir.mktmpdir('bin', DudeGrammar.run_root)
    write_claude(name)
    write_zshrc
  end

  def copy_fixture(name)
    dir = DudeGrammar.home(name)
    check_roster(name, dir)
    FileUtils.cp_r(File.join(dir, '.'), @home) if dir && File.directory?(dir)
    home_files
    write_logs(name)
  end

  def check_roster(name, dir)
    return if dir || name == NO_ROSTER || json_roster?(name)

    raise "no fixture for roster #{name}"
  end

  def json_roster?(name)
    DudeGrammar.roster_json(name, 'agents') ||
      DudeGrammar.roster_json(name, 'live')
  end

  OLD_SILOS = 'dude/silos/silo/.claude/skills/silo/silos.json'.freeze
  HOME_FILES = [
    '.claude/dude/roster.json',
    OLD_SILOS,
    'scratch/rm/*/row.json',
    '*.json'
  ].freeze

  def home_files
    HOME_FILES.each do |rel|
      Dir.glob(File.join(@home, rel)).each do |path|
        File.write(path, File.read(path).gsub('$HOME', @home))
      end
    end
  end

  def link_doms
    path = File.join(@home, '.claude/dude/roster.json')
    return unless File.file?(path)

    JSON.parse(File.read(path)).fetch('doms', {}).each do |name, dom|
      link_dom(name, dom)
    end
  end

  def link_dom(name, dom)
    label = dom['label']
    link = File.join(@home, 'dom', name)
    FileUtils.mkdir_p([File.join(@home, 'dom'), in_home(dom['path'])])
    FileUtils.ln_sf(in_home(dom['path']), link)
    FileUtils.ln_sf(name, label) if label&.start_with?(@home) && label != link
  end

  def in_home(path) = path.sub(/\A~/, @home)

  def write_zshrc(folders = [@bin, File.join(ROOT, 'bin'), ENV.fetch('PATH')])
    path = folders.join(':')
    rc = "export PATH=\"#{path}\"\nalias dude='noglob dude'\n"
    File.write(File.join(@home, '.zshrc'), rc)
  end

  def no_claude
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
  mode = tag_mode(scenario)
  caller_name = caller_of(scenario)
  needs_home = mode || caller_name || tag_kinds(scenario).any?
  roster = roster_for(scenario, needs_home)
  roster_setup(roster) if roster
  tag_files(scenario)
  claude_as(mode) if mode
  gem_as(gem_mode(scenario)) if @bin
  @session_id = caller_id(caller_name) if caller_name
end

Before('@xvcd:none') { without_xvcd }

After { stop_timer if @home }
