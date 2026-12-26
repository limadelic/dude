require 'timeout'
require 'dude/guide/clean'

RSpec.describe Dude::Guide::Clean do
  def clean(text, taken = []) = described_class.new(text, taken).html

  def built?(out)
    names = %w[
      p span code li section div footer pre ul dd dt dl
      h1 h2 strong a img
    ].join('|')
    attr = ' (class|id|aria-label|aria-hidden|role|href|src|alt)="[^"<>]*"'
    shape = %r{\A(</(#{names})>|<(#{names})(#{attr})*>)\z}
    out.scan(/<[^>]*>/).all? { |tag| tag.match?(shape) } &&
      !out.gsub(/<[^>]*>/, '').match?(/[<>]/)
  end

  hostile = [
    '<script>alert(1)</script>', '<ScRiPt >alert(1)</ScRiPt>',
    '<script src="//evil.example/x.js"></script>',
    '<scr<script>ipt>alert(1)</script>', '<img src=x onerror=alert(1)>',
    '<p ONCLICK="alert(1)">x</p>', '<p onclick/="x()">x</p>',
    "<p\nonmouseover\n=\nalert(1)>x</p>", '<p onload=alert(1)>x</p>',
    '<iframe src="https://evil.example"></iframe>', '<svg onload=alert(1)>',
    '<math><mi>x</mi></math>', '<style>p{x:y}</style>', '<base href="//evil">',
    '<meta http-equiv="refresh" content="0;url=//evil">', '<form action=x>',
    '<button>go</button>', '<input value=x>', '<link rel=import href=x>',
    '<a href="javascript:alert(1)">x</a>',
    '<a href="javascript&#58;alert(1)">x</a>',
    '<a href="&#x6A;avascript:alert(1)">x</a>',
    "<a href=\"java\tscript:alert(1)\">x</a>",
    '<a href="  JaVaScRiPt:alert(1)">x</a>',
    '<a href="data:text/html,x">x</a>', '<a href="vbscript:x">x</a>',
    '<a href="//evil.example">x</a>', '<a href="https://evil.example">x</a>',
    '<img src="data:image/png;base64,AAAA" alt="x">',
    '<img src="https://xvcd.org/../x.png" alt="x">',
    '<p>unclosed <span class="x', '<p title="a>b" onclick="c">x</p>',
    '<p title="a<b">x</p>', '</main></body>', '<p id="taken">x</p>',
    '<p id="a">x</p><p id="a">y</p>', '<p data-put="x" data-run="y">x</p>',
    '<!-- a --> <script>x</script> <!-- b -->', '<!--> <script>x--!><x>',
    '<!-- unclosed <script>', '<?xml x?><![CDATA[<script>x</script>]]>',
    '<!DOCTYPE html><html><body>x</body></html>', '<main><main>x',
    '<plaintext><script>x', '<xmp><script>x</xmp>', '<textarea><b>x'
  ]

  hostile.each do |input|
    it "gives a safe fragment for #{input.inspect}" do
      out = clean(input, ['taken'])
      expect(out).not_to match(
        /javascript|vbscript|data:|evil|on[a-z]+\s*=|style=|srcset|tabindex|
         target=|refresh|name=|data-|<\s*\/?\s*(script|iframe|svg|math|style|
         base|meta|form|button|input|link|template|object|embed|xmp)/ix
      )
      expect(built?(out)).to be true
    end
  end

  it 'drops every bad attribute and tag and keeps the text' do
    expect(clean('<p onclick="x()" style="a" class="chapter">x</p>'))
      .to eq '<p class="chapter">x</p>'
    expect(clean('<b>bold</b> <em>x</em>')).to eq 'bold x'
  end

  it 'keeps an ol bare, with no attributes' do
    expect(clean('<ol class="pattern" start="3"><li>x</li></ol>'))
      .to eq '<ol><li>x</li></ol>'
  end

  it 'drops the look class but keeps the text of its block' do
    expect(clean('<div class="look">x</div>')).to eq '<div>x</div>'
  end

  it 'drops an img from an outside address' do
    expect(clean('<img src="https://evil.example/x.png">')).to eq ''
  end

  it 'drops a style that loads an address' do
    expect(clean('<style>@import url(//evil.example);</style>x')).to eq 'x'
  end

  it 'drops main and list but keeps their words' do
    expect(clean('<main>a</main><list>b</list>')).to eq 'ab'
  end

  it 'drops a javascript link but keeps its text' do
    expect(clean('<a href="javascript&#58;x">go</a>')).to eq '<a>go</a>'
  end

  it 'keeps only a #id link' do
    expect(clean('<a href="#top">go</a>')).to eq '<a href="#top">go</a>'
    expect(clean('<a href=" #top">go</a>')).to eq '<a>go</a>'
  end

  it 'drops an img with no good src' do
    expect(clean('<img src="data:x" alt="x">')).to eq ''
    expect(clean('<img src="https://xvcd.org/a..b.png" alt="x">')).to eq ''
  end

  it 'keeps an https img on xvcd.org with escaped alt' do
    expect(clean('<img src="https://xvcd.org/a/b.png" alt="x&lt;">'))
      .to eq '<img src="https://xvcd.org/a/b.png" alt="x&lt;">'
  end

  it 'keeps only the fixed values of aria-hidden and role' do
    expect(clean('<p aria-hidden="true" role="img">x</p>'))
      .to eq '<p aria-hidden="true" role="img">x</p>'
    expect(clean('<p aria-hidden="no" role="button">x</p>')).to eq '<p>x</p>'
  end

  it 'drops an id that is taken or used before' do
    expect(clean('<p id="taken">x</p>', ['taken'])).to eq '<p>x</p>'
    expect(clean('<p id="a"><p id="a">')).to eq '<p id="a"><p></p></p>'
  end

  it 'keeps one attribute of a doubled attribute name' do
    expect(clean('<p class="pattern" class="page">x</p>'))
      .to eq '<p class="pattern">x</p>'
  end

  it 'drops the href of a link to a taken id and keeps its text' do
    expect(clean('<a href="#shell">x</a>', ['shell'])).to eq '<a>x</a>'
    expect(clean('<a href="#top">go</a>', ['shell']))
      .to eq '<a href="#top">go</a>'
  end

  it 'keeps the class and id of a section' do
    expect(clean('<section class="page" id="a">x</section>'))
      .to eq '<section class="page" id="a">x</section>'
  end

  it 'keeps the class of a text div' do
    expect(clean('<div class="text">x</div>')).to eq '<div class="text">x</div>'
  end

  it 'keeps the links and name spans of a contents list' do
    input = '<div class="contents"><ul><li><a href="#a">x</a>' \
            ' <span class="name">y</span></li></ul></div>'
    expect(clean(input)).to eq input
  end

  it 'keeps the id of a term' do
    expect(clean('<dt id="term_a">x</dt>')).to eq '<dt id="term_a">x</dt>'
  end

  it 'keeps a plain data-id on a list row' do
    expect(clean('<li data-id="the_human">x</li>'))
      .to eq '<li data-id="the_human">x</li>'
  end

  it 'cuts a data-id on another tag' do
    expect(clean('<p data-id="a">x</p>')).to eq '<p>x</p>'
  end

  it 'cuts a data-id with a bad value' do
    ['a"b', 'a b', 'javascript:x', '&lt;b&gt;', 'a..b'].each do |value|
      expect(clean(%(<li data-id='#{value}'>x</li>))).to eq '<li>x</li>'
    end
  end

  it 'escapes text once and keeps entities as they are' do
    expect(clean('a &amp; b < c > "d"'))
      .to eq 'a &amp; b &lt; c &gt; &quot;d&quot;'
    expect(clean('&amp;lt;')).to eq '&amp;lt;'
  end

  it 'drops control characters but keeps newline and tab' do
    expect(clean("a\x00b\tc\nd\x07")).to eq "ab\tc\nd"
    expect(clean('a&#1;b&#0;')).to eq 'ab'
  end

  it 'scrubs invalid UTF-8' do
    expect(clean("a\xffb".b)).to eq 'ab'
  end

  it 'closes open tags at the end and drops end tags that close nothing' do
    expect(clean('</p><div><span>x')).to eq '<div><span>x</span></div>'
    expect(clean('<div><span>x</div>y')).to eq '<div><span>x</span></div>y'
  end

  it 'keeps the depth of 32 and raises over it' do
    expect(clean('<div>' * 32))
      .to eq(('<div>' * 32) + ('</div>' * 32))
    expect { clean('<div>' * 33) }
      .to raise_error(Dude::Guide::Clean::Limit, 'nesting over 32')
  end

  it 'raises over 2 MB' do
    expect { clean('x' * (2 * 1024 * 1024 + 1)) }
      .to raise_error(Dude::Guide::Clean::Limit, 'over 2 MB')
  end

  [
    '</a', '<a ', '<!--', '<', '<script>', '<a href="', '&', '&#'
  ].each do |broken|
    it "cleans a broken text of #{broken.inspect} in time" do
      expect { Timeout.timeout(2) { clean(broken * 32_000) } }
        .not_to raise_error
    end
  end

  it 'keeps a close tag from taking the tag after it' do
    expect(clean('</a <b>x')).to eq '&lt;/a x'
  end

  it 'drops a script after a broken close tag' do
    expect(clean('</a <script>alert(1)</script>')).to eq '&lt;/a '
  end

  it 'keeps a close tag from eating the tag after a paragraph' do
    expect(clean('<p>a</p <b>b</b>')).to eq '<p>a&lt;/p b</p>'
  end

  [
    '<p class="page">a &amp; <b>b</b></p>', '<script>x', '<ScRiPt >a',
    '<a href="javascript:x">y</a> &lt;z&gt;', '<main><p>x</main>y',
    "a\x00<img src=\"https://xvcd.org/x.png\" alt='q\"'>"
  ].each do |input|
    it "gives the same again when cleaned twice: #{input.inspect}" do
      once = clean(input)
      expect(clean(once)).to eq once
    end
  end
end
