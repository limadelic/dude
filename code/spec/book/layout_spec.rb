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
end
