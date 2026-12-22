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
end
