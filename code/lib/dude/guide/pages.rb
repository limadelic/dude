module Dude
  module Guide
    class Pages
      FRAME = 'frame.html'
      FILES = {
        '/guide.css' => ['guide.css', 'text/css; charset=utf-8'],
        '/guide.js' => ['guide.js', 'text/javascript; charset=utf-8']
      }
      TYPES = {
        '.html' => 'text/html; charset=utf-8',
        '.webmanifest' => 'application/manifest+json',
        '.png' => 'image/png', '.webp' => 'image/webp'
      }

      def initialize(folder)
        @files = [FRAME, *FILES.values.map(&:first)]
          .select { |name| inside?(folder, name) }
          .to_h { |name| [name, File.read("#{folder}/#{name}")] }
      end

      def packed? = @files.key?(FRAME)

      def frame = @files[FRAME]

      def asset?(path) = FILES.key?(path)

      def asset(path) = @files[FILES.fetch(path).first]

      def type(path) = FILES.fetch(path).last

      private

      def inside?(folder, name)
        path = "#{folder}/#{name}"
        File.file?(path) &&
          File.realpath(path).start_with?("#{File.realpath(folder)}/")
      end
    end
  end
end
