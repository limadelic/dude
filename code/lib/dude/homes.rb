require_relative 'env'
require_relative 'files'

module Dude
  module Homes
    OLD = 'silos'
    NEW = 'dudes'
    INSIDE = %r{/\.claude/(?:silos|dudes)/[^/]+(?:/.*)?\z}

    def self.make(folder, name) = File.join(folder, '.claude', NEW, name)

    def self.old(folder, name) = File.join(folder, '.claude', OLD, name)

    def self.all(folder, name) = [old(folder, name), make(folder, name)]

    def self.existing(folder, name)
      was = old(folder, name)
      new = make(folder, name)
      Files.exist?(was) && !Files.exist?(new) ? was : new
    end

    def self.start(path) = path.sub(INSIDE, '')

    def self.home?(path)
      [OLD, NEW].include?(File.basename(File.dirname(path)))
    end

    def self.tilde(text)
      home = Regexp.escape(Env.home)
      text.gsub(%r{(?:\e\[[\d;]*m|(?<![\w.~/-]))\K#{home}(?=/)}, '~')
    end
  end
end
