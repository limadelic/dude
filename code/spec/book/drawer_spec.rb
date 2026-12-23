require_relative '../spec_helper'
require_relative '../../book/drawer'
require_relative '../../book/line'
require_relative '../../book/unit'

describe Book::Drawer do
  let(:units) do
    [
      unit('title', 'title', nil), unit('preface', 'preface', nil),
      unit('part', 'orders', 'Orders'), unit('pattern', 'observer', 'Observer'),
      unit('part', 'flow', 'Flow'), unit('pattern', 'mediator', 'Mediator'),
      unit('map', 'map', 'Pattern map'),
      unit('glossary', 'glossary', 'Glossary'),
      unit('index', 'index', 'Index')
    ]
  end
  let(:numbers) do
    {
      'orders' => 6, 'observer' => 8, 'flow' => 10, 'mediator' => 12,
      'map' => 14, 'glossary' => 15, 'index' => 16
    }
  end
  let(:html) { described_class.new(units, numbers).html }

  def unit(kind, id, name)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: [])
  end

  def at(text)
    html.index(text)
  end

  def line(id)
    Book::Line.of(units.find { |u| u.id == id }, numbers).to_s
  end

  it 'is a hidden aside with a scrim, a labelled button and the panel' do
    expect(html).to include(
      '<aside id="drawer" hidden>', '<div class="scrim"></div>',
      'aria-expanded="false"', 'aria-controls="drawer_panel"',
      'aria-label="Contents and index"',
      '<nav id="drawer_panel" tabindex="-1" data-end="map">'
    )
  end

  it 'puts the icon row before the scrolling list' do
    expect(at('<div class="icons">')).to be < at('<div class="list">')
  end

  it 'links the home icon to the cover' do
    expect(html).to include(
      '<a href="#cover" aria-label="Cover" title="Cover">'
    )
  end

  it 'links the index icon to the first index page' do
    expect(html).to include(
      '<a href="#index" aria-label="Index" title="Index">'
    )
  end

  it 'draws the icons at 22px in currentColor, thin line' do
    expect(html).to include(
      '<svg width="22" height="22"', 'stroke="currentColor"'
    )
  end

  it 'has a heading link to each part, with no contents heading' do
    expect(html).to include(
      '<h2><a href="#orders">Orders</a></h2>',
      '<h2><a href="#flow">Flow</a></h2>'
    )
    expect(html).not_to include('Contents</h2>')
  end

  it 'lists the patterns under the heading of their part' do
    expect(at('<h2><a href="#orders">')).to be < at(line('observer'))
    expect(at(line('observer'))).to be < at('<h2><a href="#flow">')
    expect(at('<h2><a href="#flow">')).to be < at(line('mediator'))
  end

  it 'does not list a part as an entry' do
    expect(html).not_to include('<li class="part"')
  end

  it 'lists no map, glossary or index entries' do
    expect(html).not_to include(line('map'), line('glossary'), 'Pattern map')
    expect(html.scan('<section class="group">').size).to eq(2)
  end

  it 'has no index terms' do
    expect(html).not_to include('<h2>Index</h2>', '<dt')
  end
end
