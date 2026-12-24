module Dude
  module Homes
    OLD = 'silos'
    NEW = 'dudes'
    INSIDE = %r{/\.claude/(?:silos|dudes)/[^/]+(?:/.*)?\z}

    def self.make(folder, name) = File.join(folder, '.claude', OLD, name)

    def self.dudes(folder, name) = File.join(folder, '.claude', NEW, name)

    def self.all(folder, name) = [make(folder, name), dudes(folder, name)]

    def self.existing(folder, name)
      path = dudes(folder, name)
      File.exist?(path) ? path : make(folder, name)
    end

    def self.start(path) = path.sub(INSIDE, '')

    def self.home?(path)
      [OLD, NEW].include?(File.basename(File.dirname(path)))
    end
  end
end
