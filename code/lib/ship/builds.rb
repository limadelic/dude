class Ship
  class Builds
    def initialize(path)
      @path = path
    end

    def number(commit) = known(commit) || rows.size + 1

    def record(commit, number)
      return if known(commit)

      Dude::Files.write(@path, "#{number} #{commit}\n", mode: 'a')
    end

    private

    def known(commit) = rows.map(&:split).to_h(&:reverse)[commit]

    def rows
      return [] unless Dude::Files.exist?(@path)

      Dude::Files.readlines(@path, chomp: true)
    end
  end
end
