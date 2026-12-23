require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/glossary'
require_relative '../../book/links'
require 'tmpdir'

describe Book::Glossary do
  let(:file) { File.join(Dir.mktmpdir('docs'), 'glossary.md') }
  let(:sut) { described_class.new(file, Book::Links.new({})) }
  let(:text) do
    "### Session Log\nOne long night.\n\n### agent\nA hired hand.\n"
  end

  before { BookDocs.write_file(file, text) }

  it 'lists the terms A to Z, whatever the order of the file' do
    expect(sut.terms.map(&:name)).to eq(['agent', 'Session Log'])
  end

  it 'gives each term an id with its name in lower case and _ for spaces' do
    expect(sut.terms.map(&:id)).to eq(%w[term_agent term_session_log])
  end

  it 'is the glossary page with each term and its text' do
    expect(sut.unit.pages.first).to eq(
      '<h1>Glossary</h1><dl>' \
      '<dt id="term_agent">agent</dt><dd><p>A hired hand.</p></dd>' \
      '<dt id="term_session_log">Session Log</dt>' \
      '<dd><p>One long night.</p></dd></dl>'
    )
  end

  it 'escapes a term once, and gives it an id of a-z, 0-9 and _' do
    BookDocs.write_file(file, "### Map's & <Fire>\nOne.\n")
    expect(sut.terms.map(&:id)).to eq(['term_map_s_fire'])
    expect(sut.unit.pages.first).to include(
      '<dt id="term_map_s_fire">Map&#39;s &amp; &lt;Fire&gt;</dt>'
    )
  end

  it 'links [[Names]] in a term text to their patterns' do
    BookDocs.write_file(file, "### Agent\nA [[Mediator]].\n")
    sut = described_class.new(file, Book::Links.new('Mediator' => 'mediator'))
    expect(sut.unit.pages.first).to include('<a href="#mediator">Mediator</a>')
  end

  it 'stops with the name and the glossary file when no pattern has it' do
    BookDocs.write_file(file, "### Agent\nA [[Nope]].\n")
    expect { sut.unit }.to raise_error("unknown pattern [[Nope]] in #{file}")
  end

  it 'is the glossary page, on no fixed side' do
    expect(sut.unit.id).to eq('glossary')
    expect(sut.unit.name).to eq('Glossary')
    expect(sut.unit.left).to be false
  end

  it 'gives a term 2 rows and one row for each 50 characters of its text' do
    text = Array.new(8) { |i| "### t#{i}\n#{'x' * 50}\n" }.join
    BookDocs.write_file(file, text + "### t8\n#{'x' * 51}\n")
    expect(sut.unit.pages.map { |page| page.scan('<dt ').size }).to eq([8, 1])
  end

  it 'fits exactly 24 rows on a page' do
    text = Array.new(2) { |i| "### t#{i}\n#{'x' * 500}\n" }.join
    BookDocs.write_file(file, text)
    expect(sut.unit.pages.size).to eq(1)
  end

  it 'starts a new page one row past 24' do
    text = "### t0\n#{'x' * 501}\n### t1\n#{'x' * 500}\n"
    BookDocs.write_file(file, text)
    expect(sut.unit.pages.size).to eq(2)
  end

  context 'with more terms than one page holds' do
    let(:text) { Array.new(3) { |i| "### t#{i}\n#{'x' * 500}\n" }.join }

    it 'gives each page its own list, the heading on the first page only' do
      pages = sut.unit.pages
      expect(pages.map { |page| page.scan('<dt ').size }).to eq([2, 1])
      expect(pages.first).to start_with('<h1>Glossary</h1><dl>')
      expect(pages.last).to start_with('<dl><dt id="term_t2">')
    end
  end
end
