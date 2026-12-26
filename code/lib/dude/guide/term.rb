module Dude
  module Guide
    module Term
      FOLDER = File.expand_path('term', __dir__)
      SCRIPT = 'text/javascript; charset=utf-8'
      FILES = {
        '/term/xterm.js' => ['xterm.js', SCRIPT],
        '/term/fit.js' => ['addon-fit.js', SCRIPT],
        '/term/xterm.css' => ['xterm.css', 'text/css; charset=utf-8']
      }

      def self.file?(path) = FILES.key?(path)

      def self.read(path) = File.binread(File.join(FOLDER, FILES[path].first))

      def self.type(path) = FILES[path].last
    end
  end
end
