require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/glossary'
require 'tmpdir'

describe Book::Glossary do
  let(:file) { File.join(Dir.mktmpdir('docs'), 'glossary.md') }
  let(:sut) { described_class.new(file) }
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
      '<dt id="term_agent">agent</dt><dd>A hired hand.</dd>' \
      '<dt id="term_session_log">Session Log</dt><dd>One long night.</dd>' \
      '</dl>'
    )
  end

  it 'is the glossary page, on no fixed side' do
    expect(sut.unit.id).to eq('glossary')
    expect(sut.unit.name).to eq('Glossary')
    expect(sut.unit.left).to be false
  end
end
