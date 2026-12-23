require_relative '../spec_helper'
require_relative '../../book/contents'
require_relative '../../book/unit'

describe Book::Contents do
  let(:numbers) do
    {
      'orders' => 6, 'observer' => 8, 'flow' => 10, 'mediator' => 12
    }
  end
  let(:units) do
    [
      unit('title', 'title', nil), unit('preface', 'preface', nil),
      unit('part', 'orders', 'Orders'), unit('pattern', 'observer', 'Observer'),
      unit('part', 'flow', 'Flow'), unit('pattern', 'mediator', 'Mediator')
    ]
  end
  let(:sut) { described_class.new(units, numbers) }
  let(:page) { sut.unit }
  let(:html) { page.pages.first }

  def unit(kind, id, name)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: [])
  end

  it 'is the contents page, on no fixed side' do
    expect(page.id).to eq('contents')
    expect(page.left).to be false
  end

  it 'lists each part and pattern in book order' do
    expect(html.scan(/href="#(\w+)"/).flatten).to eq(
      %w[orders observer flow mediator]
    )
  end

  it 'gives the lines of the drawer, the same as the contents page' do
    expect(sut.lines).to eq(html.scan(/<li .*?<\/li>/).join)
  end

  it 'gives each line its page number' do
    expect(html).to include(
      '<li class="pattern"><a href="#observer">' \
      '<span class="name">Observer</span>' \
      '<span class="number">8</span></a></li>'
    )
  end

  it 'does not list the title or the preface' do
    expect(html).not_to include('href="#title"', 'href="#preface"')
  end

  it 'lists no map, glossary or index, because their units do not exist' do
    expect(html).not_to match(/class="(map|glossary|index)"/)
  end

  it 'lists the map, glossary and index with their numbers' do
    units = [
      unit('map', 'map', 'Pattern map'),
      unit('glossary', 'glossary', 'Glossary'),
      unit('index', 'index', 'Index')
    ]
    numbers = { 'map' => 13, 'glossary' => 14, 'index' => 15 }
    html = described_class.new(units, numbers).unit.pages.first
    expect(html).to include(
      '<li class="map"><a href="#map"><span class="name">Pattern map</span>' \
      '<span class="number">13</span></a></li>',
      '<li class="glossary"><a href="#glossary"><span class="name">Glossary' \
      '</span><span class="number">14</span></a></li>',
      '<li class="index"><a href="#index"><span class="name">Index</span>' \
      '<span class="number">15</span></a></li>'
    )
  end

  context 'with more lines than one page holds' do
    let(:units) do
      Array.new(25) { |i| unit('pattern', "p#{i}", "Pattern #{i}") }
    end
    let(:pages) { sut.unit.pages }

    it 'gives 20 lines to a page, each page with its own list' do
      expect(pages.map { |page| page.scan('<li ').size }).to eq([20, 5])
      expect(pages.map { |page| page.scan('<ul>').size }).to eq([1, 1])
    end

    it 'puts the heading on the first page only' do
      expect(pages.map { |page| page.include?('<h1>Contents</h1>') }).to eq(
        [true, false]
      )
    end
  end
end
