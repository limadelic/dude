require_relative '../run/zsh'

module Spec
  module OpenCheck
    NAMES = %w[open xdg-open]

    def self.run(dirs, env, flags, names = NAMES)
      found = paths(env, flags, names)
      names.zip(found).each { |name, path| check(dirs, name, path) }
    end

    def self.paths(env, flags, names)
      probe = "command -v #{names.join(' ')}"
      out = Zsh.capture(env, Dir.pwd, probe, flags:).first
      out.lines(chomp: true)
    end

    def self.check(dirs, name, path)
      want = dirs.map { |dir| File.join(dir, name) }
      return if want.include?(path)

      raise "path guard: zsh runs #{name} from #{path || 'nothing'}, " \
            "not #{want.join(' or ')}"
    end
  end
end
