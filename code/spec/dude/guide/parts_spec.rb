require 'timeout'
require 'json'
require 'dude/guide/parts'

RSpec.describe Dude::Guide::Parts do
  let(:judge) do
    allowed = ['dude ls']
    Struct.new(:allowed) { def allowed?(text) = allowed.include?(text) }
      .new(allowed)
  end

  let(:entry) do
    {
      'id' => 'the_human', 'chapter' => 'the_human', 'name' => 'The human',
      'number' => 6, 'lines' => ['A made-up line.']
    }
  end

  def motd(banner = "<pre class=\"banner\">  __\n |  |\n</pre>")
    <<~HTML
      <template id="motd"><div class="motd"><span class="dude"><img src="data:image/webp;base64,AAAA" alt="x"></span><div class="facts">
      <p class="user">dude@shell</p>
      #{banner}
      <p class="name">The Dude&#39;s Guide &amp; more</p>
      <dl><dt>edition</dt><dd data-fact="edition">2026-12-25</dd><dt>chapters</dt><dd data-fact="chapters"></dd><dt>shell</dt><dd data-fact="shell">dude</dd></dl>
      </div></div></template>
    HTML
  end

  def page(title: 'The Dude&#39;s Guide', main: '<p>Hello dude</p>',
    motd: self.motd, search: [entry].to_json)
    <<~HTML
      <!DOCTYPE html>
      <html><head><title>#{title}</title></head>
      <body>#{motd}
      <main id="book">#{main}</main>
      <script type="application/json" id="search_index">#{search}</script>
      </body></html>
    HTML
  end

  def call(html) = described_class.new(html, judge, []).call

  it 'takes the four parts of a good page' do
    expect(call(page)).to eq(
      title: "The Dude's Guide",
      book: '<p>Hello dude</p>',
      banner: {
        art: "  __\n |  |\n", user: 'dude@shell',
        name: "The Dude's Guide & more", edition: '2026-12-25', shell: 'dude'
      },
      search: [entry]
    )
  end

  it 'is nil when the search holds a lone surrogate, as the parse refuses it' do
    search = '[{"chapter":"Intro","id":"a","lines":["x"],' \
      '"name":"\ud800","number":1}]'
    expect(call(page(search: search))).to be_nil
  end

  it 'is nil when the title is missing' do
    expect(call(page.sub(%r{<title>.*?</title>}, ''))).to be_nil
  end

  it 'is nil when the book is missing' do
    expect(call(page.sub('id="book"', 'id="other"'))).to be_nil
  end

  it 'takes an empty banner art when the banner is missing' do
    expect(call(page(motd: motd('')))[:banner][:art]).to eq ''
  end

  it 'takes an empty banner when the motd is missing' do
    expect(call(page(motd: ''))[:banner]).to eq(
      art: '', user: '', name: '', edition: '', shell: ''
    )
  end

  it 'is nil when the banner is two times in one motd' do
    two = "<pre class=\"banner\">a</pre><pre class=\"banner\">b</pre>"
    expect(call(page(motd: motd(two)))).to be_nil
  end

  it 'takes an empty search when the search index is missing' do
    expect(call(page.sub('id="search_index"', 'id="other"'))[:search])
      .to eq []
  end

  it 'is nil when the search index is not a list of entries' do
    expect(call(page(search: '[1]'))).to be_nil
  end

  it 'is nil when the search index is not closed' do
    html = page.sub('</script>', '').sub(/\n<\/body>/, '')
    expect(call(html)).to be_nil
  end

  it 'is nil when the motd is not closed' do
    expect(call(page(motd: motd.sub('</template>', '')))).to be_nil
  end

  it 'is nil when the banner is not closed' do
    expect(call(page(motd: motd('<pre class="banner">  __')))).to be_nil
  end

  it 'is nil when the title is two times' do
    expect(call(page.sub('</head>', '<title>x</title></head>'))).to be_nil
  end

  it 'is nil when the book is two times' do
    expect(call(page + '<main id="book">x</main>')).to be_nil
  end

  it 'is nil when the banner is two times' do
    expect(call(page(motd: motd + motd))).to be_nil
  end

  it 'is nil when the search index is two times' do
    expect(call(page + "<script id='search_index'>[]</script>")).to be_nil
  end

  it 'is nil when an entry has a wrong key' do
    bad = entry.merge('title' => 'x').tap { |e| e.delete('name') }
    expect(call(page(search: [bad].to_json))).to be_nil
  end

  it 'is nil when an entry has an extra key' do
    expect(call(page(search: [entry.merge('x' => 1)].to_json))).to be_nil
  end

  it 'is nil when a number is in lines' do
    bad = entry.merge('lines' => ['a', 7])
    expect(call(page(search: [bad].to_json))).to be_nil
  end

  it 'is nil when the search index is bad JSON' do
    expect(call(page(search: '[{"id":'))).to be_nil
  end

  it 'drops a book id that the frame has' do
    html = page(main: '<h2 id="shell">a</h2>')
    expect(described_class.new(html, judge, ['shell']).call[:book])
      .to eq '<h2>a</h2>'
  end

  it 'drops a script inside the book' do
    result = call(page(main: '<p>a</p><script>alert(1)</script>'))
    expect(result[:book]).to eq '<p>a</p>'
  end

  it 'marks a listed command and not a refused one' do
    main = "<pre><code><span class=\"front dude\">dude:~$</span> dude ls\n" \
      "<span class=\"front dude\">dude:~$</span> dude rm x\n</code></pre>"
    book = call(page(main: main))[:book]
    expect(book).to include('data-put="dude ls"')
    expect(book.scan('data-put').size).to eq 1
  end

  it 'is nil when the book is over the limit of Clean' do
    expect(call(page(main: 'a' * (2 * 1024 * 1024 + 1)))).to be_nil
  end

  it 'decodes the entities of title and banner one time' do
    art = "<pre class=\"banner\">a &amp;amp; b</pre>"
    result = call(page(title: '&amp;lt;', motd: motd(art)))
    expect(result[:title]).to eq '&lt;'
    expect(result[:banner][:art]).to eq 'a &amp; b'
  end

  it 'ignores a book inside a comment or a script' do
    expect(call("<!-- #{page} -->")).to be_nil
    expect(call("<script>var x = '#{page}';</script>")).to be_nil
  end

  it 'is nil when the html is not valid UTF-8' do
    expect(call(page + "\xff")).to be_nil
  end

  it 'keeps the good page when the search holds a title, book and motd' do
    tags = ['<title>x</title>', '<main id="book">x</main>']
    tags << '<template id="motd">x</template>'
    line = entry.merge('lines' => tags)
    expect(call(page(search: [line].to_json)))
      .to eq(call(page).merge(search: [line]))
  end

  it 'is nil when the title is only in the search' do
    line = entry.merge('lines' => ['<title>x</title>'])
    head = '<title>The Dude&#39;s Guide</title>'
    html = page(search: [line].to_json).sub(head, '')
    expect(call(html)).to be_nil
  end

  def cpu_of(html)
    clock = -> { Process.clock_gettime(Process::CLOCK_PROCESS_CPUTIME_ID) }
    3.times.map do
      start = clock.call
      call(html)
      clock.call - start
    end.min
  end

  it 'takes no square time for a broken text' do
    small = page(main: '<p<script' * 50_000)
    large = page(main: '<p<script' * 200_000)
    ratio = Timeout.timeout(60) { cpu_of(large) / cpu_of(small) }
    expect(ratio).to be < 8
  end
end
