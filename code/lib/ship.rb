require 'json'
require 'open3'
require 'shellwords'
require 'tmpdir'

class Ship
  REPO = 'limadelic/dude'
  VERSION = /(s\.version\s+= ')([^']+)'/
  LINK = %w[
    -o ConnectTimeout=10 -o ServerAliveInterval=5 -o ServerAliveCountMax=3
  ]
  NOISE = 'open terminal failed: not a terminal'

  def initialize(commit, host, builds)
    @commit = run('git rev-parse', 'git', 'rev-parse', commit).strip
    @host = host
    @builds = builds
  end

  def call
    gate
    send_gem
    prove
    record
    puts "#{version} is on #{@host}"
  end

  private

  def gate
    abort "#{@commit} has no green CI" unless green?
    abort "#{@host} does not answer" unless answers?
  end

  def send_gem
    Dir.mktmpdir { |folder| install(build(folder)) }
  end

  def install(gem)
    run('scp', 'scp', '-q', *LINK, gem, "#{@host}:/tmp/")
    there('gem install', "gem install --no-document /tmp/#{File.basename(gem)}")
  end

  def green?
    runs = run(
      'green check', 'gh', 'run', 'list', '-R', REPO, '--workflow', 'cukes.yml',
      '--commit', @commit, '--event', 'push', '--limit', '1',
      '--json', 'status,conclusion'
    )
    newest = JSON.parse(runs).first
    newest&.values_at('status', 'conclusion') == %w[completed success]
  end

  def answers? = ssh('true').last.success?

  def build(folder)
    export(folder)
    stamp("#{folder}/code/duder.gemspec")
    run('gem build', 'gem', 'build', 'duder.gemspec', chdir: "#{folder}/code")
    "#{folder}/code/duder-#{version}.gem"
  end

  def export(folder)
    top = run('git rev-parse', 'git', 'rev-parse', '--show-toplevel').strip
    tar = File.join(folder, 'dude.tar')
    run('git archive', 'git', '-C', top, 'archive', '-o', tar, @commit, 'code')
    run('tar', 'tar', '-x', '-C', folder, '-f', tar)
  end

  def stamp(path)
    text = File.read(path)
    @base = text[VERSION, 2]
    text.sub!(VERSION) { "#{$1}#{version}'" }
    text.sub!(/^end\s*\z/, "  s.metadata['commit'] = '#{@commit}'\nend\n")
    File.write(path, text)
  end

  def version = "#{@base}.#{number}"

  def number = @number ||= known || rows.size + 1

  def rows = File.exist?(@builds) ? File.readlines(@builds, chomp: true) : []

  def known = rows.map(&:split).to_h(&:reverse)[@commit]

  def record
    File.write(@builds, "#{number} #{@commit}\n", mode: 'a') unless known
  end

  def prove
    there('dude help', 'dude help')
    spec = there(
      'gem metadata', "gem specification duder -v #{version} metadata"
    )
    abort "#{@host} has another build" unless spec.include?(@commit)
    prove_version
  end

  def prove_version
    output = there('dude version', 'dude version')
    lines = output.lines.map(&:strip).reject { |line| line.include?(NOISE) }
    return if lines.include?(version)

    abort "#{@host} does not show #{version}\n#{output}"
  end

  def there(step, command) = check(step, ssh(command))

  def ssh(command)
    line = "zsh -lic #{Shellwords.escape(command)}"
    Open3.capture2e('ssh', '-n', *LINK, @host, line)
  end

  def run(step, *command, **options)
    check(step, Open3.capture2e(*command, **options))
  end

  def check(step, result)
    output, status = result
    return output if status.success?

    abort "#{step} failed, exit #{status.exitstatus}\n#{output}"
  end
end
