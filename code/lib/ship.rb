require 'json'
require_relative 'dude/files'
require_relative 'ship/shell'
require_relative 'ship/builds'
require_relative 'ship/package'
require_relative 'dude/terminal'

class Ship
  Files = Dude::Files
  Terminal = Dude::Terminal
  REPO = 'limadelic/dude'

  def initialize(ref, host, builds)
    @ref = ref
    @host = host
    @shell = Shell.new(host)
    @builds = Builds.new(builds)
  end

  def call
    gate
    send_gem
    prove
    record
    Terminal.puts "#{@version} is on #{@host}"
  end

  private

  def commit
    @commit ||= @shell.run('git rev-parse', 'git', 'rev-parse', @ref).strip
  end

  def package = @package ||= Package.new(commit, @shell)

  def number = @number ||= @builds.number(commit)

  def gate
    Terminal.abort "#{commit} has no green CI" unless green?
    Terminal.abort "#{@host} does not answer" unless @shell.answers?
  end

  def send_gem
    Files.mktmpdir do |folder|
      gem, @version = package.build(folder, number)
      install(gem)
    end
  end

  def install(gem)
    name = File.basename(gem)
    @shell.copy(gem)
    @shell.there('gem install', "gem install --no-document /tmp/#{name}")
  end

  def green?
    runs = @shell.run(
      'green check', 'gh', 'run', 'list', '-R', REPO,
      '--workflow', 'cukes.yml', '--commit', commit,
      '--event', 'push', '--limit', '1', '--json', 'status,conclusion'
    )
    newest = JSON.parse(runs).first
    newest&.values_at('status', 'conclusion') == %w[completed success]
  end

  def record = @builds.record(commit, number)

  def prove
    @shell.there('dude help', 'dude help')
    spec = @shell.there(
      'gem metadata', "gem specification duder -v #{@version} metadata"
    )
    Terminal.abort "#{@host} has another build" \
      unless spec.include?(commit)
    prove_shown
  end

  def prove_shown
    output = @shell.there('dude version', 'dude version')
    return if output.lines.map(&:strip).include?(@version)

    Terminal.abort "#{@host} does not show #{@version}\n#{output}"
  end
end
