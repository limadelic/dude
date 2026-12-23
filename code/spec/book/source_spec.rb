require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/source'
require 'tmpdir'

describe Book::Source do
  let(:sut) { described_class.new(docs, numbers) }
  let(:numbers) { { 'observer' => 8, 'mediator' => 12 } }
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

  it 'gives each unit one page per --- piece of its file, and a part a list' do
    expect(units.map { |unit| unit.pages.size }).to eq([2, 2, 2, 2, 1])
  end

  it 'gives a part a second page that lists its patterns' do
    expect(units[1].pages.last).to include(
      '<a href="#observer">', '<span class="number">8</span>'
    )
  end

  it 'gives a part one list page for each 18 of its patterns' do
    19.times do |i|
      BookDocs.write_file(
        File.join(docs, 'parts', '01_orders', format('%02d_extra%d.md', i, i)),
        "# Extra #{i}\n\nMore.\n"
      )
    end
    expect(units[1].pages.count { |page| page.include?('<ul>') }).to eq(2)
  end

  it 'starts every unit on a left page' do
    expect(units.map(&:left)).to all(be true)
  end

  it 'names each unit by the heading of its file' do
    expect(units.map(&:name)).to eq(
      %w[Preface Orders Observer Flow Mediator]
    )
  end

  it 'makes [[Names]] links to their patterns' do
    expect(units[2].pages[1]).to include('<a href="#mediator">Mediator</a>')
  end

  it 'stops on an unknown [[name]] in a doc file that is no part or pattern' do
    BookDocs.write_file(
      File.join(docs, 'glossary.md'), "### Nope\nSee [[Nowhere]].\n"
    )
    expect { units }.to raise_error(
      "unknown pattern [[Nowhere]] in #{File.join(docs, 'glossary.md')}"
    )
  end

  it 'gives a pattern an id of a-z, 0-9 and _, whatever its file name' do
    BookDocs.write_file(
      File.join(docs, 'parts', '01_orders', "02_Map's & Fire.md"),
      "# Fire\n\nHot.\n"
    )
    expect(units.map(&:id)).to include('map_s_fire')
  end
end
