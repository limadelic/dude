require 'tmpdir'

module MadeUpPages
  FILES = {
    'frame.html' => <<~HTML,
      <!doctype html>
      <html>
      <head>
      <meta name="dude-live" content="">
      <meta name="dude-line" content="">
      <title></title>
      </head>
      <body>
      <pre class="banner" aria-hidden="true"></pre>
      <p class="user"></p>
      <p class="name"></p>
      <dl><dd data-fact="edition"></dd><dd data-fact="shell"></dd></dl>
      <main id="book"></main>
      <script type="application/json" id="search_index"></script>
      </body>
      </html>
    HTML
    'guide.css' => "body { color: red; }\n",
    'guide.js' => "window.made = 'up';\n"
  }

  def made_up_pages
    folder = Dir.mktmpdir
    FILES.each { |name, text| File.write(File.join(folder, name), text) }
    folder
  end
end
