require 'fileutils'

module BookDocs
  FILES = {
    'title.md' => "# The Dude’s Patterns\n\nfor Extreme Vibe Coding\n",
    'theme/template.html.erb' => <<~HTML,
      <title><%= title %></title>
      <style><%= css %></style>
      <%= main %>
      <script><%= js %></script>
    HTML
    'theme/book.css' => "p { color: red }\n",
    'theme/cover.css' => ".cover { color: red; background: url(cover.webp) }\n",
    'theme/cover.webp' => 'webp bytes',
    'theme/face.css' => ".face { background: url(cover_face.webp) }\n",
    'theme/book.js' => "var book = 1;\n",
    'theme/drawer.css' => "#drawer[hidden] { display: none }\n",
    'theme/drawer.js' => "var drawer = 1;\n",
    'theme/matrix.css' => "p { color: green }\n",
    'theme/letters.json' => %({"T": ["TT", "T "]}),
    'theme/rain.js' => "var rain = 1;\n",
    'theme/shell.js' => "var shell = 1;\n",
    'theme/theme.js' => "var theme = 1;\n",
    'preface.md' => <<~MD,
      # Preface

      Why this book exists.

      ---

      More preface.
    MD
    'glossary.md' => <<~MD,
      ### route
      The way through.

      ### Agent
      A hired hand.
    MD
    'parts/01_orders/part.md' => "# Orders\n\nHow work is ordered.\n",
    'parts/01_orders/01_observer.md' => <<~MD,
      # Observer

      One object tells many.

      ~~~
      A --> B
      ~~~

      ---

      ## How it works

      See [[Mediator]].

      ## When to use it

      Always.

      ## Example

      None.
    MD
    'parts/02_flow/part.md' => "# Flow\n\nHow work moves.\n",
    'parts/02_flow/02_mediator.md' => <<~MD
      # Mediator

      One object routes the talk.

      ~~~
      A -> M
      ~~~
    MD
  }

  def self.write(docs)
    FILES.each { |path, text| write_file(File.join(docs, path), text) }
    docs
  end

  def self.write_file(file, text)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end
end
