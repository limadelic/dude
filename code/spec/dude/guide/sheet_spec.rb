require 'dude/guide/sheet'

RSpec.describe Dude::Guide::Sheet do
  let(:frame) do
    <<~HTML
      <!doctype html>
      <html lang="en" data-theme="matrix">
      <head>
      <title></title>
      </head>
      <body>
      <main id="book"></main>
      <meta name="dude-live" content="">
      <meta name="dude-line" content="">
      <template id="motd"><div class="motd">
      <span class="dude"><img src="cover.webp" alt=""></span><div class="facts">
      <p class="user"></p>
      <pre class="banner" aria-hidden="true"></pre>
      <p class="name"></p>
      <dl><dt>edition</dt><dd data-fact="edition"></dd>
      <dt>shell</dt><dd data-fact="shell"></dd></dl>
      </div></div></template>
      <script type="application/json" id="search_index">[]</script>
      </body>
      </html>
    HTML
  end

  let(:parts) do
    {
      title: 'The Guide',
      book: '<p>Chapter one</p>',
      banner: {
        art: 'ART', user: 'the user', name: 'dude', edition: '1', shell: 'zsh'
      },
      search: [
        { id: 'a', chapter: 'Intro', name: 'Hi', number: 1, lines: ['x'] }
      ]
    }
  end

  def fill(data = parts) = described_class.new(frame, data).html

  it 'fills the title' do
    expect(fill).to include('<title>The Guide</title>')
  end

  it 'puts the book in as it is' do
    expect(fill).to include('<main id="book"><p>Chapter one</p></main>')
  end

  it 'fills each banner text in its place' do
    expect(fill).to include(
      '<pre class="banner" aria-hidden="true">ART</pre>',
      '<p class="user">the user</p>',
      '<p class="name">dude</p>',
      '<dd data-fact="edition">1</dd>',
      '<dd data-fact="shell">zsh</dd>'
    )
  end

  it 'fills the search index as json' do
    expect(fill).to include(
      '<script type="application/json" id="search_index">' \
      '[{"id":"a","chapter":"Intro","name":"Hi","number":1,"lines":["x"]}]' \
      '</script>'
    )
  end

  it 'escapes the title and the banner' do
    data = parts.merge(
      title: '<b>"Dude"</b>',
      banner: parts[:banner].merge(user: "<b>'x'</b>")
    )
    expect(fill(data)).to include(
      '<title>&lt;b&gt;&quot;Dude&quot;&lt;/b&gt;</title>',
      '<p class="user">&lt;b&gt;&#39;x&#39;&lt;/b&gt;</p>'
    )
  end

  it 'writes < in the search index as \u003c' do
    data = parts.merge(search: [{ id: 'a', name: '</script>' }])
    expect(fill(data)).to include(
      '[{"id":"a","name":"\u003c/script>"}]</script>'
    )
  end

  it 'keeps \0 and a second book place as plain text' do
    data = parts.merge(
      title: '\0 <main id="book"></main>',
      search: [{ id: 'a', name: '\1 &' }]
    )
    html = fill(data)
    expect(html).to include(
      '<title>\0 &lt;main id=&quot;book&quot;&gt;&lt;/main&gt;</title>',
      '[{"id":"a","name":"\\\\1 &"}]'
    )
    expect(html.scan('<main id="book">').size).to eq 1
  end

  it 'keeps the dude picture' do
    expect(fill).to include(
      '<span class="dude"><img src="cover.webp" alt=""></span>'
    )
  end

  it 'raises its own error when the frame lacks a place' do
    no_title = frame.sub('<title></title>', '')
    expect { described_class.new(no_title, parts).html }
      .to raise_error(Dude::Guide::Sheet::Missing, %r{<title>})
  end

  it 'raises its own error when there is no frame' do
    expect { described_class.new(nil, parts).html }
      .to raise_error(Dude::Guide::Sheet::Missing)
  end

  it 'marks the page saved when the parts are a saved copy' do
    expect(fill(parts.merge(saved: true)))
      .to include('<meta name="dude-live" content="saved">')
  end

  it 'leaves the live mark empty when the parts are fresh' do
    expect(fill(parts.merge(saved: false)))
      .to include('<meta name="dude-live" content="">')
  end

  it 'puts the line in its meta, escaped with quotes' do
    expect(fill(parts.merge(line: %(<b>"x" & </script>))))
      .to include(
        '<meta name="dude-line" content="&lt;b&gt;&quot;x&quot; &amp; ' \
        '&lt;/script&gt;">'
      )
  end

  it 'leaves the line meta empty when there is no line' do
    expect(fill(parts.merge(line: nil)))
      .to include('<meta name="dude-line" content="">')
  end

  it 'leaves the rest empty for nil parts' do
    expect(fill(nil)).to include(
      '<main id="book"></main>',
      '<title></title>',
      '<meta name="dude-live" content="">'
    )
  end

  def hostile(field)
    raw = '<img src=x onerror=alert(1)>'
    return parts.merge(title: raw) if field == :title
    return parts.merge(search: [{ id: 'a', name: raw }]) if field == :search

    parts.merge(banner: parts[:banner].merge(field => raw))
  end

  esc = '&lt;img src=x onerror=alert(1)&gt;'
  FIELDS = {
    title: esc, art: esc, user: esc, name: esc, edition: esc, shell: esc,
    search: '\u003cimg src=x onerror=alert(1)>'
  }

  FIELDS.each do |field, shown|
    it "shows the #{field} text as plain words, never as a tag" do
      html = fill(hostile(field))
      expect(html).not_to include('<img src=x')
      expect(html).to include(shown)
    end
  end
end
