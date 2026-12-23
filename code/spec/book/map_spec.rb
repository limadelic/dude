require_relative '../spec_helper'
require_relative '../../book/map'
require_relative '../../book/unit'

describe Book::Map do
  let(:links) do
    '<p><a href="#borrowed_shoes">Borrowed Shoes</a>, ' \
    '<a href="#cold_coffee">Cold Coffee</a> and ' \
    '<a href="#borrowed_shoes">Borrowed Shoes</a> again.</p>'
  end
  let(:units) do
    [
      unit('part', 'the_road', 'The Road', []),
      unit('pattern', 'red_convertible', 'Red Convertible', [links]),
      unit('pattern', 'cold_coffee', 'Cold Coffee', ['<p>Plain.</p>']),
      unit('part', 'the_lanes', 'The Lanes', []),
      unit('pattern', 'borrowed_shoes', 'Borrowed Shoes', ['<p>Plain.</p>'])
    ]
  end
  let(:sut) { described_class.new(units) }
  let(:page) { sut.unit }
  let(:html) { page.pages.first }

  def unit(kind, id, name, pages)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: pages)
  end

  it 'is the pattern map, on no fixed side' do
    expect(page.id).to eq('map')
    expect(page.name).to eq('Pattern map')
    expect(page.left).to be false
  end

  it 'escapes a name once' do
    map = described_class.new([unit('part', 'maps', "Map's & <Fire>", [])])
    expect(map.unit.pages.first).to include(
      '<a href="#maps">Map&#39;s &amp; &lt;Fire&gt;</a>'
    )
  end

  it 'lists the parts and patterns in one flat list, with the links' do
    expect(html).to eq(
      '<h1>Pattern map</h1><ul class="map">' \
      '<li class="part"><a href="#the_road">The Road</a></li>' \
      '<li class="pattern"><a href="#red_convertible">Red Convertible</a>' \
      '<span class="to"><a href="#borrowed_shoes">Borrowed Shoes</a>, ' \
      '<a href="#cold_coffee">Cold Coffee</a></span></li>' \
      '<li class="pattern"><a href="#cold_coffee">Cold Coffee</a></li>' \
      '<li class="part"><a href="#the_lanes">The Lanes</a></li>' \
      '<li class="pattern"><a href="#borrowed_shoes">Borrowed Shoes</a></li>' \
      '</ul>'
    )
  end

  context 'with more lines than one page holds' do
    let(:units) do
      [unit('part', 'the_road', 'The Road', [])] +
        Array.new(20) { |i| unit('pattern', "p#{i}", "Pattern #{i}", []) }
    end
    let(:pages) { sut.unit.pages }

    it 'gives 20 rows to a page, each page with its own list' do
      expect(pages.map { |page| page.scan('<li ').size }).to eq([20, 1])
      expect(pages.map { |page| page.scan('<ul ').size }).to eq([1, 1])
    end

    it 'puts the heading on the first page only' do
      expect(pages.map { |page| page.include?('<h1>Pattern map</h1>') }).to eq(
        [true, false]
      )
    end
  end

  it 'gives a line one row for each 50 characters of its text' do
    units = Array.new(19) { |i| unit('pattern', "p#{i}", "Pattern #{i}", []) }
    units << unit('pattern', 'long', 'x' * 51, [])
    pages = described_class.new(units).unit.pages
    expect(pages.map { |page| page.scan('<li ').size }).to eq([19, 1])
  end
end
