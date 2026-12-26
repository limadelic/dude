require 'tmpdir'
require 'dude/guide/saved'

RSpec.describe Dude::Guide::Saved do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:path) { File.join(@dir, 'dude', 'guide.json') }
  let(:sut) { described_class.new(path) }
  let(:page) { Dude::Guide::Download::Page.new('<p>hi</p>', '"abc"') }

  it 'reads back the text, the etag and the time it was written' do
    sut.write(page, 100)
    copy = sut.read
    expect([copy.text, copy.etag, copy.at]).to eq ['<p>hi</p>', '"abc"', 100]
  end

  it 'writes the time now when no time is given' do
    sut.write(page)
    expect(sut.read.at).to be_within(5).of(Time.now.to_i)
  end

  it 'reads nil when the file is missing' do
    expect(sut.read).to be_nil
  end

  it 'reads nil when the file is not JSON' do
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, 'not json {')
    expect(sut.read).to be_nil
  end

  it 'reads nil when the fields are wrong' do
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, '{"text":3,"at":"now"}')
    expect(sut.read).to be_nil
  end

  it 'reads nil when the file is over the file limit' do
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, 'x' * (Dude::Guide::Saved::LIMIT + 1))
    expect(sut.read).to be_nil
  end

  it 'reads back a page at the limit full of quotes' do
    text = '"' * Dude::Guide::Download::BYTES
    quotes = Dude::Guide::Download::Page.new(text, '"abc"')
    sut.write(quotes, 100)
    expect(sut.read.text).to eq quotes.text
  end

  it 'reads nil when the page text is over 10 MB' do
    FileUtils.mkdir_p(File.dirname(path))
    big = 'x' * (Dude::Guide::Download::BYTES + 1)
    File.write(path, JSON.generate(text: big, etag: nil, at: 1))
    expect(sut.read).to be_nil
  end

  it 'names the temp file apart for each thread' do
    names = []
    allow(File).to receive(:rename).and_wrap_original do |rename, from, to|
      names << from
      rename.call(from, to)
    end
    Thread.new { sut.write(page) }.join
    Thread.new { sut.write(page) }.join
    expect(names.uniq.size).to eq 2
  end

  it 'leaves no temp file behind when the rename fails' do
    allow(File).to receive(:rename).and_raise(Errno::EACCES)
    sut.write(page)
    expect(Dir.children(File.dirname(path))).to eq []
  end

  it 'reads nil when the bytes are not UTF-8' do
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, '{"text":"' + "\xff\xfe".b + '","at":1}')
    expect(sut.read).to be_nil
  end

  it 'does not raise when the folder cannot be made' do
    File.write(File.join(@dir, 'blocked'), 'a file, not a folder')
    blocked = described_class.new(File.join(@dir, 'blocked', 'guide.json'))
    expect { blocked.write(page) }.not_to raise_error
  end

  it 'does not raise when the folder is read-only and keeps the good copy' do
    sut.write(page, 100)
    before = File.binread(path)
    folder = File.dirname(path)
    File.chmod(0o555, folder)
    expect { sut.write(Dude::Guide::Download::Page.new('new', nil), 200) }
      .not_to raise_error
    File.chmod(0o755, folder)
    expect(File.binread(path)).to eq before
  ensure
    File.chmod(0o755, folder) if folder
  end
end
