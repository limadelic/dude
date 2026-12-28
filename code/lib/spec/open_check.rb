require_relative 'path/host'

module Spec
  def self.open_check = OpenCheck

  module OpenCheck
    NAMES = %w[open xdg-open]

    def self.names = NAMES

    def self.run(dirs, env, flags, names = NAMES)
      found = paths(env, flags, names)
      names.zip(found).each { |name, path| check(dirs, name, path) }
    end

    def self.paths(env, flags, names)
      probe = "command -v #{names.join(' ')}"
      out = Path.host.shell(env, 'zsh', *flags, probe)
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
