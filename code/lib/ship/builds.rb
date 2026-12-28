class Ship
  class Builds
    def initialize(path, files: Dude::Files)
      @path = path
      @files = files
    end

    def number(commit) = known(commit) || rows.size + 1

    def record(commit, number)
      return if known(commit)

      @files.write(@path, "#{number} #{commit}\n", mode: 'a')
    end

    private

    def known(commit) = rows.map(&:split).to_h(&:reverse)[commit]

    def rows = @files.exist?(@path) ? @files.readlines(@path, chomp: true) : []
  end
end
