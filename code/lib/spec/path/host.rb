require 'fileutils'
require 'open3'
require 'tmpdir'

module Spec
  module Path
    def self.host = Host

    module Host
      def self.mktmpdir(prefix)
        Dir.mktmpdir(prefix)
      end

      def self.files(dir)
        Dir.glob(File.join(dir, '**', '*')).select { |path| File.file?(path) }
      end

      def self.binread(path)
        File.binread(path)
      end

      def self.read(path)
        File.exist?(path) ? File.read(path) : ''
      end

      def self.script(path, text)
        File.write(path, text)
        File.chmod(0o755, path)
      end

      def self.remove(path)
        FileUtils.rm_rf(path)
      end

      def self.which(name, path)
        hits = path.split(':').map { |dir| File.join(dir, name) }
        hits.find { |file| File.executable?(file) }.to_s
      end

      def self.shell(env, *argv)
        Open3.capture3(env, *argv).first
      end

      def self.at_exit(&block)
        Kernel.at_exit(&block)
      end
    end
  end
end
