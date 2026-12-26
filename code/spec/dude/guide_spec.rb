require 'tmpdir'
require 'dude/guide'
require_relative '../support/made_up_pages'

RSpec.describe Dude::Guide do
  include MadeUpPages

  let(:pages) { Dude::Guide::Pages.new(made_up_pages) }
  let(:book) { { book: '<main>Hello dude</main>', line: nil } }
  let(:source) { double(call: book) }
  let(:opener) { double(call: nil) }
  let(:server) { double(url: 'http://127.0.0.1:1/?token=t', call: nil, stop: nil) }

  before do
    allow(Dude::Guide::Server).to receive(:new).and_return(server)
  end

  def run(**over)
    described_class.call(pages: pages, source: source, opener: opener, **over)
  end

  it 'aborts when the pages are not packed' do
    empty = Dude::Guide::Pages.new(Dir.mktmpdir)
    expect { run(pages: empty) }.to raise_error(SystemExit, /pack it first/)
  end

  it 'asks the source for the book exactly once' do
    expect(source).to receive(:call).once.and_return(book)
    expect { run }.to output.to_stdout
  end

  it 'aborts with the line of a source that has no book' do
    allow(source).to receive(:call).and_return(line: 'The Guide is gone, man.')
    expect { run }.to raise_error(SystemExit, /gone/)
    expect(Dude::Guide::Server).not_to have_received(:new)
  end

  it 'prints the line of an old copy of the book' do
    old = book.merge(line: 'Old copy, man.')
    allow(source).to receive(:call).and_return(old)
    expect { run }.to output(/Old copy, man\./).to_stdout
  end

  it 'prints where the Guide is open and how to close it' do
    expect { run }.to output(
      "The guide is open at http://127.0.0.1:1/?token=t\n" \
      "Press Ctrl-C to close it.\n"
    ).to_stdout
  end

  it 'opens the url with the opener' do
    expect { run }.to output.to_stdout
    expect(opener).to have_received(:call).with('http://127.0.0.1:1/?token=t')
  end

  it 'starts the server after the opener' do
    order = []
    allow(opener).to receive(:call) { order << :open }
    allow(server).to receive(:call) { order << :serve }
    expect { run }.to output.to_stdout
    expect(order).to eq %i[open serve]
  end

  it 'ends clean on Ctrl-C during the download' do
    allow(source).to receive(:call).and_raise(Interrupt)
    expect { run }.not_to raise_error
    expect(Dude::Guide::Server).not_to have_received(:new)
  end

  context 'with no saved copy of the book' do
    let(:real) { Dude::Guide::Source.new(double(allowed?: true), path) }
    let(:path) { File.join(Dir.mktmpdir, 'guide.json') }

    def fetch_gives(value)
      allow(Dude::Guide::Download).to receive(:new)
        .and_return(double(call: value))
    end

    def stop_with_one_line(line)
      expect { run(source: real) }.to raise_error(SystemExit)
        .and output("#{line}\n").to_stderr
      expect(Dude::Guide::Server).not_to have_received(:new)
    end

    it 'stops with one line when there is no net' do
      fetch_gives(:net)
      net = 'The first start gets the book from the internet. ' \
        'Connect, then run dude guide again.'
      stop_with_one_line(net)
    end

    it 'stops with one line when the book does not parse' do
      fetch_gives(Dude::Guide::Download::Page.new('not a book', '"e"'))
      stop_with_one_line(
        'The book did not arrive complete. Run dude guide again later.'
      )
    end
  end

  it 'stops the server on Ctrl-C while it serves' do
    allow(server).to receive(:call).and_raise(Interrupt)
    expect { run }.to output.to_stdout
    expect(server).to have_received(:stop)
  end
end
