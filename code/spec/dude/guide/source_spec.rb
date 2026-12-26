require 'tmpdir'
require 'json'
require 'dude/guide/judge'
require 'dude/guide/source'
require 'open3'

RSpec.describe 'the guide frame under a C locale' do
  it 'loads with the frame read as UTF-8' do
    lib = File.expand_path('../../../lib', __dir__)
    env = {
      'LANG' => 'C', 'LC_ALL' => 'C', 'RUBYOPT' => nil,
      'RUBYLIB' => nil, 'BUNDLE_GEMFILE' => nil
    }
    out, status = Open3.capture2e(
      env, RbConfig.ruby, '-I', lib, '-e',
      "require 'dude/guide/source'; p Dude::Guide::Source::TAKEN.size"
    )
    expect(status).to be_success, out
  end
end

RSpec.describe Dude::Guide::Source do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'dude', 'guide.json') }
  let(:saved) { Dude::Guide::Saved.new(path) }
  let(:now) { Time.now.to_i }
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

  def motd
    <<~HTML
      <template id="motd"><div class="motd"><span class="dude"><img src="data:image/webp;base64,AAAA" alt="x"></span><div class="facts">
      <p class="user">dude@shell</p>
      <pre class="banner">  __\n |  |\n</pre>
      <p class="name">The Dude&#39;s Guide &amp; more</p>
      <dl><dt>edition</dt><dd data-fact="edition">2026-12-25</dd><dt>chapters</dt><dd data-fact="chapters"></dd><dt>shell</dt><dd data-fact="shell">dude</dd></dl>
      </div></div></template>
    HTML
  end

  def good = page

  def page(main: '<p>Hello dude</p>', search: [entry].to_json)
    <<~HTML
      <!DOCTYPE html>
      <html><head><title>The Dude&#39;s Guide</title></head>
      <body>#{motd}
      <main id="book">#{main}</main>
      <script type="application/json" id="search_index">#{search}</script>
      </body></html>
    HTML
  end

  def refused = page(search: 'not a list')

  def copy(text = good, etag = '"abc"', at = now)
    saved.write(Dude::Guide::Download::Page.new(text, etag), at)
  end

  def ask = described_class.new(judge, path).call

  def download(result, etag = nil)
    client = double(call: result)
    expect(Dude::Guide::Download).to receive(:new).with(etag).and_return(client)
  end

  def new_page(text, etag = '"new"')
    Dude::Guide::Download::Page.new(text, etag)
  end

  it 'takes a fresh good copy with no request, saved false and no line' do
    copy
    expect(Dude::Guide::Download).not_to receive(:new)
    expect(ask).to include(book: '<p>Hello dude</p>', saved: false, line: nil)
  end

  it 'drops a book id that is a real id of the frame' do
    copy(page(main: '<span id="search">x</span>'))
    expect(ask[:book]).to eq '<span>x</span>'
  end

  it 'gives a run button to a line the judge takes, not to one it refuses' do
    line = '<span class="front dude">dude:~$</span> '
    lines = "#{line}dude ls\n#{line}dude ls | sh\n"
    copy(page(main: "<pre><code>#{lines}</code></pre>"))
    real = described_class.new(Dude::Guide::Judge.new, path).call
    expect(real[:book].scan('class="put"').size).to eq 1
  end

  it 'asks with the etag of a stale good copy' do
    copy(good, '"abc"', now - 601)
    download(:not_changed, '"abc"')
    ask
  end

  it 'asks with no etag when there is no copy' do
    download(:net)
    expect(ask).to eq(
      line: 'The first start gets the book from the internet. ' \
        'Connect, then run dude guide again.'
    )
  end

  it 'asks with no etag when the copy is refused now' do
    copy(refused)
    download(:bad)
    expect(ask).to eq(
      line: 'The book did not arrive complete. Run dude guide again later.'
    )
  end

  it 'saves a new page that passes and says saved false' do
    download(new_page(good))
    expect(ask).to include(saved: false, line: nil)
    expect(saved.read.etag).to eq '"new"'
  end

  it 'keeps the saved copy when a new page is refused' do
    copy(good, '"abc"', now - 601)
    download(new_page(refused), '"abc"')
    expect(ask).to include(
      book: '<p>Hello dude</p>', saved: true,
      line: 'The new book did not arrive complete, so this is your ' \
        'last saved copy.'
    )
  end

  it 'keeps the bytes of a good copy after a refused page' do
    copy(good, '"abc"', now - 601)
    before = File.binread(path)
    download(new_page(refused), '"abc"')
    ask
    expect(File.binread(path)).to eq before
  end

  it 'says the bad book line when a new page is refused and there is no copy' do
    download(new_page(refused))
    expect(ask).to eq(
      line: 'The book did not arrive complete. Run dude guide again later.'
    )
  end

  it 'says the bad book line when not changed and there is no copy' do
    download(:not_changed)
    expect(ask).to eq(
      line: 'The book did not arrive complete. Run dude guide again later.'
    )
  end

  it 'takes the saved copy on not changed, saved false, with a new time' do
    copy(good, '"abc"', now - 601)
    download(:not_changed, '"abc"')
    expect(ask).to include(saved: false, line: nil)
    expect(saved.read.at).to be_within(5).of(now)
  end

  it 'takes the saved copy when there is no net, however old' do
    copy(good, '"abc"', now - 10_000_000)
    download(:net, '"abc"')
    expect(ask).to include(
      book: '<p>Hello dude</p>', saved: true,
      line: 'There is no internet connection, so this is your last ' \
        'saved copy of the book.'
    )
  end

  it 'says the no net line when there is no net and no copy' do
    download(:net)
    expect(ask).to eq(
      line: 'The first start gets the book from the internet. ' \
        'Connect, then run dude guide again.'
    )
  end

  it 'counts a copy from the future as old' do
    copy(good, '"abc"', now + 3600)
    download(:not_changed, '"abc"')
    expect(ask).to include(saved: false, line: nil)
  end

  it 'still gives the page when the copy cannot be written' do
    folder = File.dirname(path)
    FileUtils.mkdir_p(folder)
    File.chmod(0o555, folder)
    download(new_page(good))
    expect(ask).to include(saved: false, line: nil)
  ensure
    File.chmod(0o755, folder) if folder
  end
end
