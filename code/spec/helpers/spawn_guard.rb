class SpawnGuardError < Exception; end

module SpawnGuard
  PATTERN = /transcript scan/

  def self.check!(args)
    cmd = args.join(' ')
    raise SpawnGuardError, "blocked spawn: #{cmd}" if cmd.match?(PATTERN)
  end
end

class << Process
  alias real_spawn spawn

  def spawn(*args)
    SpawnGuard.check!(args)
    real_spawn(*args)
  end
end
