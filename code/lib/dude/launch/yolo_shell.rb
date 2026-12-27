require 'shellwords'

module Dude
  module Launch
    class YoloShell
      RC = { 'zsh' => '~/.zshrc', 'bash' => '~/.bashrc' }

      def initialize(env = ENV)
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

      def usable?(path) = File.file?(path) && File.executable?(path)

      def on_path?(kind)
        @env.fetch('PATH', '').split(':').any? do |dir|
          File.executable?(File.join(dir, kind))
        end
      end
    end
  end
end
