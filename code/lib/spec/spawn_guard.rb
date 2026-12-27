require 'open3'
require 'pty'
require_relative 'spawn_guard/spawn_guard_error'
require_relative 'spawn_guard/through'

module Spec
  module SpawnGuard
    NAMES = %w[claude security]
    PATTERN = /transcript scan/
    WORD = /[\s;|&()`'"<>]+/
    FORK_USERS = %w[pomo/launcher.rb]
    OPEN3 = %i[popen3 popen2 popen2e capture3 capture2 capture2e]
    PIPELINE = %i[pipeline pipeline_r pipeline_w pipeline_rw pipeline_start]

    class << self
      attr_accessor :through
    end

    self.through = Through.new

    def self.check!(name, args)
      return if name == :fork && forking_user?

      cmd = args.join(' ')
      return unless refused?(name, args, cmd)

      raise SpawnGuardError, "blocked #{name}: #{cmd}"
    end

    def self.refused?(name, args, cmd)
      return true if name == :fork

      cmd.match?(PATTERN) || words(args).intersect?(NAMES)
    end

    def self.forking_user?(path = caller_locations(3, 1).first.path)
      path.end_with?(*FORK_USERS)
    end

    def self.words(args)
      args.reject { |arg| arg.is_a?(Hash) }
        .flat_map { |text| text.to_s.split(WORD) }
        .map { |word| File.basename(word) }
    end

    def self.seam(owner, names)
      names.each { |name| wrap(owner, name) }
    end

    def self.wrap(owner, name)
      real = owner.instance_method(name)
      scope = visibility(owner, name)
      owner.define_method(name, &guard(real, name))
      owner.send(scope, name)
    end

    def self.guard(real, name)
      proc do |*args, **opts, &block|
        SpawnGuard.check!(name, args)
        SpawnGuard.through.call(real, self, *args, **opts, &block)
      end
    end

    def self.visibility(owner, name)
      owner.private_method_defined?(name) ? :private : :public
    end

    seam(Process.singleton_class, %i[spawn fork exec])
    seam(Kernel, [:spawn, :system, :exec, :'`', :fork])
    seam(Kernel.singleton_class, [:spawn, :system, :exec, :'`', :fork])
    seam(IO.singleton_class, %i[popen])
    seam(Open3.singleton_class, OPEN3)
    seam(Open3.singleton_class, PIPELINE)
    seam(PTY.singleton_class, %i[spawn])
  end
end
