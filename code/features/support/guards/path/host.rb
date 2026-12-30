require_relative '../../../../lib/dude/files'
require_relative '../../../../lib/dude/shell'

module Spec
  module Path
    module Host
      Files = Dude::Files
      Shell = Dude::Shell

      def self.mktmpdir(prefix)
        Files.mktmpdir(prefix)
      end

      def self.files(dir)
        Files.glob(File.join(dir, '**/*')).select { |path| Files.file?(path) }
      end

      def self.binread(path)
        Files.binread(path)
      end

      def self.read(path)
        Files.exist?(path) ? Files.read(path) : ''
      end

      def self.script(path, text)
        Files.write(path, text)
        Files.chmod(0o755, path)
      end

      def self.remove(path)
        Files.rm_rf(path)
      end

      def self.which(name, path)
        hits = path.split(':').map { |dir| File.join(dir, name) }
        hits.find { |file| Files.executable?(file) }.to_s
      end

      def self.shell(env, *argv)
        Shell.capture3(env, *argv).first
      end

      def self.at_exit(&block)
        Shell.at_exit(&block)
      end
    end
  end
end
