require 'json'

module Dude
  module StatusLine
    module StatusFile
      def self.load(dir)
        return {} unless File.exist?(path(dir))

        JSON.load_file(path(dir)) rescue {}
      end

      def self.save(dir, status)
        temp_path = "#{path(dir)}.tmp.#{$$}"

        File.write(temp_path, JSON.generate(status))
        File.rename(temp_path, path(dir))
      end

      def self.home
        File.join(Dir.home, '.claude')
      end

      def self.path(dir)
        File.join(dir, 'status.json')
      end
    end
  end
end
