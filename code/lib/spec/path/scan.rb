module Spec
  module Path
    class Scan
      DIRS = %w[lib bin spec features]
      PATHS = '(?:/usr/bin|/bin|/usr/sbin|/usr/local/bin|' \
              '/opt/homebrew/bin|/\.local/bin)'
      GUARDED = '(?:open|claude|security|xdg-open)'
      FULL = %r{#{PATHS}/#{GUARDED}\b}

      def self.hits(root)
        paths = DIRS.flat_map { |dir| files(File.join(root, dir)) }
        paths.flat_map { |path| scan(path) }
      end

      def self.files(dir)
        Dir.glob(File.join(dir, '**', '*')).select { |path| File.file?(path) }
      end

      def self.scan(path)
        lines = File.binread(path).lines
        lines.grep(FULL).map { |line| "#{path}: #{line.strip}" }
      end
    end
  end
end
