require 'shellwords'
require_relative '../env'
require_relative '../files'

module Dude
  module Launch
    class YoloShell
      RC = { 'zsh' => '~/.zshrc', 'bash' => '~/.bashrc' }

      def initialize(env = Env)
        @env = env
      end

      def argv(line)
        kind = name
        return Shellwords.split(line) unless kind

        [kind, '-c', "source #{RC[kind]}; #{line}"]
      end

      private

      def name
        path = @env['SHELL'].to_s
        kind = File.basename(path)
        kind if RC.key?(kind) && usable?(path) && on_path?(kind)
      end

      def usable?(path) = Files.file?(path) && Files.executable?(path)

      def on_path?(kind)
        @env.fetch('PATH', '').split(':').any? do |dir|
          Files.executable?(File.join(dir, kind))
        end
      end
    end
  end
end
