require_relative '../spec_helper'
require_relative '../../book/contents'
require_relative '../../book/drawer'
require_relative '../../book/index'
require_relative '../../book/term'
require_relative '../../book/unit'

describe Book::Drawer do
  let(:units) do
    [
      unit('part', 'orders', 'Orders'),
      unit('pattern', 'observer', 'Observer'),
      unit('glossary', 'glossary', 'Glossary')
    ]
  end
  let(:terms) { [Book::Term.new('agent', 'A hired hand.')] }
  let(:numbers) { { 'orders' => 6, 'observer' => 8, 'glossary' => 14 } }
  let(:html) { described_class.new(units, terms, numbers).html }

  def unit(kind, id, name)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: [])
  end

  it 'holds the contents lines and the index sections' do
    expect(html).to include(
      Book::Contents.new(units, numbers).lines,
      Book::Index.new(units, terms, numbers).sections
    )
  end

  it 'is a hidden aside with a scrim, a labelled button and the panel' do
    expect(html).to include(
      '<aside id="drawer" hidden>', '<div class="scrim"></div>',
      'aria-expanded="false"', 'aria-controls="drawer_panel"',
      'aria-label="Contents and index"',
      '<nav id="drawer_panel" tabindex="-1">'
    )
  end
end
