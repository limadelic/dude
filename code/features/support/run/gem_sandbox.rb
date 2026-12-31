require 'bundler'
require 'open3'
require 'tmpdir'

module GemSandbox
  PATH_SEP = File::PATH_SEPARATOR
  RUBY_ASKS = 'puts Dir.home, Dir.tmpdir, Gem.bindir'.freeze

  def self.check!(env, root)
    answers(env).each do |name, path|
      next if inside?(path, root)

      raise "#{name} is not under #{root}: #{path}"
    end
  end

  def self.answers(env)
    home, tmp, bin = ask(env, 'ruby', '-rtmpdir', '-e', RUBY_ASKS)
    gem_home = ask(env, 'gem', 'env', 'home').first.to_s
    gem_path = ask(env, 'gem', 'env', 'gempath')
      .first.split(PATH_SEP)
    [['HOME', home], ['GEM_HOME', gem_home]] +
      gem_path.map { ['GEM_PATH', _1] } +
      [['Gem.bindir', bin], ['TMPDIR', tmp]]
  end

  def self.ask(env, *cmd)
    out, err, status = Bundler.with_unbundled_env do
      Open3.capture3(env, *cmd)
    end
    raise "#{cmd.join(' ')} failed: #{err}" unless status.success?

    out.lines(chomp: true)
  end

  def self.inside?(path, root)
    real(path).start_with?("#{real(root)}/")
  end

  def self.real(path)
    return File.realpath(path) if File.exist?(path)

    parent = File.dirname(path)
    parent == path ? path : File.join(real(parent), File.basename(path))
  end
end
