require 'open3'
require 'pty'

class SpawnGuardError < Exception; end

module SpawnGuard
  NAMES = %w[claude security]
  PATTERN = /transcript scan/
  SHELL = /&&|\|\||[;|&()`\n]/
  FORK_USERS = %w[pomo/timer.rb pomo/launcher.rb].freeze
  OPEN3 = %i[popen3 popen2 popen2e capture3 capture2 capture2e]

  def self.check!(name, args, all: false)
    return if name == :fork && forking_user?

    cmd = args.join(' ')
    return unless refused?(name, args, cmd, all)

    raise SpawnGuardError, "blocked #{name}: #{cmd}"
  end

  def self.refused?(name, args, cmd, all)
    return true if name == :fork

    cmd.match?(PATTERN) || programs(args, all).intersect?(NAMES)
  end

  def self.forking_user?(path = caller_locations(3, 1).first.path)
    path.end_with?(*FORK_USERS)
  end

  def self.programs(args, all)
    commands = args.reject { |arg| arg.is_a?(Hash) }
    commands = commands.first(1) unless all
    commands.flat_map { |cmd| names(cmd) }
  end

  def self.names(cmd)
    case cmd
    when Array then [File.basename(cmd.first.to_s)]
    when String then cmd.split(SHELL).map { |part| word(part) }
    else []
    end
  end

  def self.word(part)
    File.basename(part.split.find { |text| !text.include?('=') }.to_s)
  end

  def self.seam(owner, names, all: false)
    names.each { |name| wrap(owner, name, all:) }
  end

  def self.wrap(owner, name, all:)
    real = owner.instance_method(name)
    owner.define_method(name, &guard(real, name, all))
    owner.send(visibility(owner, name), name)
  end

  def self.guard(real, name, all)
    proc do |*args, **opts, &block|
      SpawnGuard.check!(name, args, all:)
      real.bind_call(self, *args, **opts, &block)
    end
  end

  def self.visibility(owner, name)
    owner.private_method_defined?(name) ? :private : :public
  end

  seam(Process.singleton_class, %i[spawn fork])
  seam(Kernel, [:spawn, :system, :exec, :'`', :fork])
  seam(Kernel.singleton_class, [:spawn, :system, :exec, :'`', :fork])
  seam(IO.singleton_class, %i[popen])
  seam(Open3.singleton_class, OPEN3)
  seam(Open3.singleton_class, %i[pipeline], all: true)
  seam(PTY.singleton_class, %i[spawn])
end
