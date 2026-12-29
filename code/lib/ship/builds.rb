require_relative '../dude/files'

class Ship
  class Builds
    Files = Dude::Files

    def initialize(path)
      @path = path
    end

    def number(commit) = known(commit) || rows.size + 1

    def record(commit, number)
      return if known(commit)

      Files.write(@path, "#{number} #{commit}\n", mode: 'a')
    end

    private

    def known(commit) = rows.map(&:split).to_h(&:reverse)[commit]

    def rows
      return [] unless Files.exist?(@path)

      Files.readlines(@path, chomp: true)
    end
  end
end
