require 'open3'
require 'dude/guide/clean'
require 'dude/guide/commands'

RSpec.describe Dude::Guide::Commands do
  let(:judge) do
    allowed = ['dude ls', 'dude new walter', 'dude yolo']
    Struct.new(:allowed) { def allowed?(text) = allowed.include?(text) }
      .new(allowed)
  end

  def marks(raw)
    html = Dude::Guide::Clean.new(raw, []).html
    described_class.new(html, judge).html
  end

  def stays(raw)
    expect(marks(raw)).to eq Dude::Guide::Clean.new(raw, []).html
  end

  def code(text) = "<pre><code>#{text}\n</code></pre>"

  def prompt = '<span class="front dude">dude:~$</span> '

  def plain(text) = code("#{prompt}#{text}")

  def marked(text) = code("#{prompt}#{put(text)}")

  def put(text)
    attrs = 'class="put" role="button" tabindex="0"'
    %(<span #{attrs} data-put="#{text}">#{text}</span>)
  end

  it 'marks dude ls and dude new walter after a dude prompt' do
    expect(marks(plain('dude ls'))).to eq marked('dude ls')
    expect(marks(plain('dude new walter'))).to eq marked('dude new walter')
  end

  it 'marks dude yolo after a dude prompt' do
    expect(marks(plain('dude yolo'))).to eq marked('dude yolo')
  end

  it 'starts no process while marking' do
    %i[` spawn system].each do |m|
      allow_any_instance_of(Object).to receive(m).and_raise('spawned')
    end
    allow(Open3).to receive(:capture2).and_raise('spawned')
    allow(IO).to receive(:popen).and_raise('spawned')
    expect(marks(plain('dude new walter'))).to eq marked('dude new walter')
    expect(marks(plain('dude yolo'))).to eq marked('dude yolo')
  end

  it 'marks dude ls when the space is inside the prompt span' do
    inside = '<span class="front dude">dude:~$ </span>'
    raw = code("#{inside}dude ls")
    expect(marks(raw)).to eq code("#{inside}#{put('dude ls')}")
    expect(marks(raw)).to include('data-put="dude ls"')
  end

  it 'leaves what the judge refuses when the space is inside the span' do
    inside = '<span class="front dude">dude:~$ </span>'
    stays(code("#{inside}rm -rf x"))
    stays(code("#{inside}dude ls; rm x"))
  end

  it 'marks a dude command after a you prompt' do
    you = '<span class="front you">you$</span> '
    expect(marks(code("#{you}dude ls"))).to eq code("#{you}#{put('dude ls')}")
  end

  it 'leaves what the judge refuses' do
    lines = [
      'claude', 'ls', 'rm -rf x', 'dude ls; rm x', 'dude ls && x',
      'dude ls | sh', 'dude $(x)', 'dude `x`', 'dude ls > f'
    ]
    lines.each { |text| stays(plain(text)) }
  end

  it 'leaves a command with a tag inside' do
    stays(plain('dude <span>ls</span>'))
  end

  it 'leaves a command outside pre and code' do
    stays("<p>#{prompt}dude ls</p>")
    stays("<p><code>#{prompt}dude ls</code></p>")
  end

  it 'leaves a line without the prompt span' do
    stays(code('dude ls'))
  end

  it 'leaves a line after a session prompt' do
    stays(code('<span class="front session">&gt;</span> dude ls'))
  end

  it 'leaves output lines' do
    raw = code("#{prompt}dude ls\n  dude")
    expect(marks(raw)).to eq code("#{prompt}#{put('dude ls')}\n  dude")
    stays(code("#{prompt}x\ndude ls"))
  end

  it 'leaves a look alike or zero width char in the command' do
    ["dude l\u0455", "dude ls\u200b", "dude ls\u202e", 'dude l&#x0455;']
      .each { |text| stays(plain(text)) }
  end

  it 'leaves a quote that tries to leave the attribute' do
    stays(plain('dude ls&quot; data-put=&quot;rm -rf x'))
    stays(plain('dude ls&#34; onclick=&#34;x'))
  end

  it 'drops data-put from the raw text' do
    raw = code(%(#{prompt}dude <span class="put" data-put="rm">ls</span>))
    expect(marks(raw)).not_to include('data-put')
    expect(marks(raw)).not_to include('class="put"')
  end

  it 'gives only strict tags and the put span from hostile text' do
    raw = [
      plain('dude ls" onclick="x'), plain('dude ls&quot;&gt;&lt;x'),
      plain('<a href="javascript:x">dude ls</a>'),
      plain('dude ls</code><img src=x onerror=y>'),
      code('<span class="put" data-put="rm" onclick="x">dude ls</span>'),
      code('<span class="front dude" onclick="x">dude:~$</span> dude ls'),
      plain('dude l&#x0455;'), plain('dude ls &#0; x')
    ].join
    out = marks(raw)
    strict = %r{\A(</\w+>|<\w+( [a-z-]+="[^"<>]*")*>)\z}
    attrs = 'class="put" role="button" tabindex="0" data-put="[^"<>]*"'
    shown = %r{\A<span #{attrs}>\z}
    expect(out.scan(/<[^>]*>/)).to all(match(strict).or(match(shown)))
    expect(out.gsub(/<[^>]*>/, '')).not_to match(/[<>"']/)
  end
end
