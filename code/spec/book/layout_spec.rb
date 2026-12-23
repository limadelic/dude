require_relative '../spec_helper'
require_relative '../../book/layout'
require_relative '../../book/unit'

describe Book::Layout do
  let(:sut) { described_class.new(units) }
  let(:sections) do
    sut.html.scan(%r{<section class="([^"]+)" id="([^"]+)">})
  end
  let(:title) { unit('title', 'title', false, ['t']) }
  let(:part) { unit('part', 'orders', true, ['p']) }
  let(:pattern) { unit('pattern', 'observer', true, %w[a b]) }
  let(:units) { [title, part, pattern] }

  def unit(kind, id, left, pages)
    Book::Unit.new(kind: kind, id: id, left: left, pages: pages)
  end

  it 'adds a blank page before a unit that must start on a left page' do
    expect(sections.map(&:last)).to eq(
      %w[title orders orders_blank observer observer_2]
    )
  end

  it 'puts odd pages on the right and even pages on the left' do
    expect(sections.map(&:first)).to eq(
      [
        'page right title', 'page left part', 'page right blank',
        'page left pattern', 'page right pattern'
      ]
    )
  end

  it 'gives the page number of each page by its id' do
    expect(sut.numbers).to eq(
      'title' => 1, 'orders' => 2, 'orders_blank' => 3,
      'observer' => 4, 'observer_2' => 5
    )
  end

  it 'starts with a left endpaper before the first page' do
    expect(sut.html).to start_with(
      '<section class="page left endpaper"></section>'
    )
  end

  it 'adds no right endpaper after an odd last page' do
    expect(sut.html).not_to include('page right endpaper')
  end

  it 'gives the page number of each term in a page body' do
    glossary = unit(
      'glossary', 'glossary', false,
      ['<dt id="term_a">A</dt>', '<dt id="term_b">B</dt>']
    )
    expect(described_class.new([title, glossary]).numbers).to eq(
      'title' => 1, 'glossary' => 2, 'glossary_2' => 3,
      'term_a' => 2, 'term_b' => 3
    )
  end

  context 'when the last page is even' do
    let(:units) { [title, part] }

    it 'ends with a right endpaper after the last page' do
      expect(sut.html).to end_with(
        '<section class="page right endpaper"></section>'
      )
    end

    it 'keeps the numbers of the pages' do
      expect(sut.numbers).to eq('title' => 1, 'orders' => 2)
    end
  end
end
