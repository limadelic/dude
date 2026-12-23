require_relative '../spec_helper'
require_relative '../../book/index'
require_relative '../../book/term'
require_relative '../../book/unit'

describe Book::Index do
  let(:units) do
    [
      unit('part', 'orders', 'Orders'),
      unit('pattern', 'observer', 'Observer'),
      unit('pattern', 'mediator', 'Mediator')
    ]
  end
  let(:terms) do
    [
      Book::Term.new('route', 'The way through.'),
      Book::Term.new('agent', 'A hired hand.')
    ]
  end
  let(:numbers) do
    {
      'observer' => 8, 'mediator' => 12, 'term_agent' => 14, 'term_route' => 15
    }
  end
  let(:sut) { described_class.new(units, terms, numbers) }
  let(:page) { sut.unit }
  let(:html) { page.pages.first }

  def unit(kind, id, name)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: [])
  end

  it 'is the index page, on no fixed side' do
    expect(page.id).to eq('index')
    expect(page.name).to eq('Index')
    expect(page.left).to be false
  end

  it 'escapes a letter heading and a name once' do
    index = described_class.new([unit('pattern', 'fire', '<Fire>')], [], {})
    expect(index.unit.pages.first).to include('<h2>&lt;</h2>', '&lt;Fire&gt;')
  end

  it 'lists patterns and terms A to Z, not case sensitive' do
    expect(html).to eq(
      '<h1>Index</h1>' \
      '<h2>A</h2><ul>' \
      '<li class="term"><a href="#term_agent"><span class="name">agent' \
      '</span><span class="number">14</span></a></li></ul>' \
      '<h2>M</h2><ul>' \
      '<li class="pattern"><a href="#mediator"><span class="name">Mediator' \
      '</span><span class="number">12</span></a></li></ul>' \
      '<h2>O</h2><ul>' \
      '<li class="pattern"><a href="#observer"><span class="name">Observer' \
      '</span><span class="number">8</span></a></li></ul>' \
      '<h2>R</h2><ul>' \
      '<li class="term"><a href="#term_route"><span class="name">route' \
      '</span><span class="number">15</span></a></li></ul>'
    )
  end

  def letters(prefix, count)
    Array.new(count) do |i|
      unit('pattern', "#{prefix}#{i}", "#{prefix.upcase}#{i}")
    end
  end

  def heads(pages)
    pages.map { |page| page.scan(%r{<h2>(\w)</h2>}).flatten }
  end

  it 'keeps a letter whole on a page, the next letter on the next page' do
    units = letters('a', 20) + letters('b', 20)
    pages = described_class.new(units, [], {}).unit.pages
    expect(heads(pages)).to eq([%w[A], %w[B]])
  end

  it 'fits 40 rows on a page: a heading and its entries' do
    units = letters('a', 19) + letters('b', 19)
    pages = described_class.new(units, [], {}).unit.pages
    expect(heads(pages)).to eq([%w[A B]])
  end

  it 'starts a new page one row past 40' do
    units = letters('a', 20) + letters('b', 19)
    pages = described_class.new(units, [], {}).unit.pages
    expect(heads(pages)).to eq([%w[A], %w[B]])
  end

  it 'puts the heading on the first page only' do
    units = letters('a', 20) + letters('b', 20)
    pages = described_class.new(units, [], {}).unit.pages
    expect(pages.map { |page| page.start_with?('<h1>Index</h1>') }).to eq(
      [true, false]
    )
  end
end
