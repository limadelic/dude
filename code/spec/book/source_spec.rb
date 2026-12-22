require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/source'
require 'tmpdir'

describe Book::Source do
  let(:sut) { described_class.new(docs) }
  let(:docs) { BookDocs.write(Dir.mktmpdir('docs')) }
  let(:units) { sut.units }
  let(:kinds) { units.map { |unit| [unit.kind, unit.id] } }

  it 'lists the preface, then each part with its patterns' do
    expect(kinds).to eq(
      [
        %w[preface preface], %w[part orders], %w[pattern observer],
        %w[part flow], %w[pattern mediator]
      ]
    )
  end

  it 'gives each unit one page per --- piece of its file' do
    expect(units.map { |unit| unit.pages.size }).to eq([2, 1, 2, 1, 1])
  end

  it 'starts every unit on a left page' do
    expect(units.map(&:left)).to all(be true)
  end
end
